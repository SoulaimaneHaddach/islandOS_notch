import AppKit
import SwiftUI

@MainActor
final class IslandController {
    var onMoodChange: (PetMood) -> Void = { _ in }
    private let model = IslandModel()
    private let panel = IslandPanel()
    private let keepAwake = KeepAwake()
    private let camera = MirrorCamera()
    private let mostCopied = 20
    private lazy var lockScreen = LockScreenController(
        islandModel: model,
        sendMusicCommand: { [weak self] command in self?.sendMusicCommand(command) },
        onLock: { [weak self] in self?.closeForLock() }
    )
    private var layout: IslandLayout?
    private var mouseMonitors: [Any] = []
    private var batteryMonitor: BatteryMonitor?
    private var calendarMonitor: CalendarMonitor?
    private var musicMonitor: MusicMonitor?
    private var fileDragMonitor: FileDragMonitor?
    private var swipeMonitor: SwipeMonitor?
    private var copyMonitor: CopyMonitor?
    private var gitHubMonitor: GitHubMonitor?
    private var lastPageSize: CGSize?
    private var coverSong: Song?
    private var coverTask: Task<Void, Never>?
    private var briefTask: Task<Void, Never>?
    private var focusTask: Task<Void, Never>?
    private var settingsTask: Task<Void, Never>?
    private var latestEvent: CalendarEvent?
    private var joinedEvent: CalendarEvent?
    private var monthEvents: [CalendarEvent] = []
    private var isCalendarAllowed = true
    private var isMusicOn = false
    private var mood = PetMood.normal {
        didSet {
            if mood != oldValue {
                onMoodChange(mood)
            }
        }
    }

    func start(openSettings: @escaping () -> Void) {
        let hostingView = IslandHostingView(rootView: IslandView(
            model: model,
            cameraPreview: camera.preview,
            startFocus: { [weak self] minutes in self?.startFocus(minutes: minutes) },
            stopFocus: { [weak self] in self?.stopFocus() },
            toggleAwake: { [weak self] in self?.toggleAwake() },
            toggleMirror: { [weak self] in self?.toggleMirror() },
            sendMusicCommand: { [weak self] command in self?.sendMusicCommand(command) },
            moveFileDrag: { [weak self] in self?.updateHover() },
            removeFiles: { [weak self] files in self?.removeFiles(files) },
            openSettings: openSettings,
            selectDay: { [weak self] day in self?.model.selectedDay = day },
            moveMonth: { [weak self] months in self?.moveMonth(by: months) },
            showToday: { [weak self] in self?.showToday() },
            joinMeeting: { [weak self] event in self?.joinMeeting(event) },
            showPage: { [weak self] page in self?.showPage(page) },
            copyAgain: { [weak self] copied in self?.copyMonitor?.copy(copied.text) }
        ))
        hostingView.sizingOptions = []
        hostingView.safeAreaRegions = []
        panel.contentView = FileDropView(content: hostingView) { [weak self] files in
            self?.addFiles(files)
        }
        moveToNotch()
        watchMouse()
        watchFileDrags()
        watchSwipes()
        watchBattery()
        watchMusic()
        watchGitHub()
        watchSettings()
        lockScreen.start()
    }

    func moveToNotch() {
        lockScreen.moveToNotch()
        guard let screen = NSScreen.forIsland else {
            layout = nil
            panel.orderOut(nil)
            return
        }
        let newLayout = IslandLayout(screen: screen)
        layout = newLayout
        model.collapsedSize = newLayout.collapsedSize
        model.wideSize = newLayout.wideSize
        model.musicSize = newLayout.musicSize
        model.notchHeight = newLayout.notchSize.height
        updateExpandedSize()
        panel.setFrame(newLayout.windowFrame, display: true)
        panel.orderFrontRegardless()
        updateHover()
    }

    private func watchMouse() {
        let global = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] _ in
            self?.updateHover()
        }
        let local = NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
            self?.updateHover()
            return event
        }
        mouseMonitors = [global, local].compactMap { $0 }
    }

    private func watchFileDrags() {
        let monitor = FileDragMonitor(
            onMove: { [weak self] in self?.updateFileDrag() },
            onEnd: { [weak self] in self?.endFileDrag() }
        )
        monitor.start()
        fileDragMonitor = monitor
    }

    private func watchSwipes() {
        let monitor = SwipeMonitor(
            canSwipe: { [weak self] in self?.canSwipe ?? false },
            onMove: { [weak self] distance in self?.movePage(by: distance) },
            onSwipe: { [weak self] isLeft in self?.swipePage(isLeft: isLeft) }
        )
        monitor.start()
        swipeMonitor = monitor
    }

    private var canSwipe: Bool {
        guard let layout, model.state == .expanded, model.pages.count > 1 else { return false }
        return !layout.isMouseOnShelf(NSEvent.mouseLocation)
    }

    private func movePage(by distance: Double) {
        if distance == 0 {
            showPage(model.page)
        } else {
            model.pageOffset = nextPage(isLeft: distance < 0) == nil ? distance * 0.25 : distance
        }
    }

    private func swipePage(isLeft: Bool) {
        guard let page = nextPage(isLeft: isLeft) else {
            showPage(model.page)
            return
        }
        HoverFeel.tick()
        showPage(page)
    }

    private func nextPage(isLeft: Bool) -> IslandPage? {
        guard let index = model.pages.firstIndex(of: model.page) else { return nil }
        let next = index + (isLeft ? 1 : -1)
        return model.pages.indices.contains(next) ? model.pages[next] : nil
    }

    private func showPage(_ page: IslandPage) {
        if page != model.page {
            lastPageSize = model.expandedSize
            closeMirror()
        }
        withAnimation(.snappy) {
            model.page = page
            model.pageOffset = 0
            updateExpandedSize()
        }
    }

    private func watchGitHub() {
        gitHubMonitor = GitHubMonitor { [weak self] state in
            self?.model.gitHub = state
            self?.applyPages()
        }
    }

    private func watchCopies() {
        let monitor = CopyMonitor(
            onCopy: { [weak self] text in self?.addCopied(text) },
            onBlock: { [weak self] isBlocked in self?.model.isCopyBlocked = isBlocked }
        )
        monitor.start()
        copyMonitor = monitor
    }

    private func stopWatchingCopies() {
        copyMonitor?.stop()
        copyMonitor = nil
        model.copied = []
    }

    private func addCopied(_ text: String) {
        guard let copied = model.copied.first(where: { $0.text == text }) ?? CopiedText(text) else { return }
        let others = model.copied.filter { $0.id != copied.id }
        model.copied = Array(([copied] + others).prefix(mostCopied))
    }

    private func updateExpandedSize() {
        layout?.page = model.page
        layout?.showsSong = model.song != nil
        layout?.showsMirror = model.isMirrorOpen
        layout?.showsShelf = model.showsShelf
        model.expandedSize = layout?.expandedSize ?? .zero
    }

    private func updateFileDrag() {
        guard let layout, Setting.fileShelf.isOn else { return }
        let isOnIsland = layout.isMouseOnIsland(NSEvent.mouseLocation, state: model.state)
        if isOnIsland != model.isDroppingFile {
            model.isDroppingFile = isOnIsland
            updateExpandedSize()
        }
        if isOnIsland {
            if model.page != .home { showPage(.home) }
            setState(.expanded)
        } else if model.state == .expanded {
            setState(restingState)
        }
    }

    private func endFileDrag() {
        model.isDroppingFile = false
        updateExpandedSize()
        updateHover()
    }

    private func addFiles(_ files: [URL]) {
        guard Setting.fileShelf.isOn else { return }
        for file in files where !model.files.contains(file) {
            model.files.append(file)
        }
        endFileDrag()
    }

    private func removeFiles(_ files: [URL]) {
        model.files.removeAll { files.contains($0) }
        updateExpandedSize()
    }

    private func removeMissingFiles() {
        removeFiles(model.files.filter { !FileManager.default.fileExists(atPath: $0.path) })
    }

    private func watchBattery() {
        let monitor = BatteryMonitor { [weak self] status in
            self?.updateBattery(status)
        }
        monitor.start()
        batteryMonitor = monitor
    }

    private func watchCalendar() {
        let monitor = CalendarMonitor { [weak self] status in
            self?.updateCalendar(status)
        }
        monitor.start()
        calendarMonitor = monitor
    }

    private func watchMusic() {
        let monitor = MusicMonitor { [weak self] player, song in
            self?.updateSong(song, from: player)
        }
        monitor.start()
        musicMonitor = monitor
    }

    private func watchSettings() {
        applySettings()
        settingsTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: UserDefaults.didChangeNotification) {
                self?.applySettings()
            }
        }
    }

    private func applySettings() {
        if Setting.events.isOn, calendarMonitor == nil {
            watchCalendar()
        }
        showLatestEvent()
        if Setting.music.isOn != isMusicOn {
            isMusicOn.toggle()
            if isMusicOn {
                showPlayingSong()
            } else {
                showSong(nil)
            }
        }
        if !Setting.fileShelf.isOn, !model.files.isEmpty {
            removeFiles(model.files)
        }
        if !Setting.keepAwake.isOn, model.isAwake {
            toggleAwake()
        }
        model.songNeighbor = SongNeighbor.saved
        gitHubMonitor?.update()
        applyPages()
        updateMood()
    }

    private func applyPages() {
        if Setting.copied.isOn != (copyMonitor != nil) {
            Setting.copied.isOn ? watchCopies() : stopWatchingCopies()
        }
        var pages = [IslandPage.home]
        if Setting.copied.isOn { pages.append(.copied) }
        if model.gitHub != .off { pages.append(model.showsGitHubAtHome ? .focus : .gitHub) }
        pages.append(.calendar)
        guard pages != model.pages else { return }
        model.pages = pages
        if !pages.contains(model.page) {
            showPage(.home)
        }
    }

    private func showPlayingSong() {
        for player in MusicPlayer.allCases {
            if let song = MusicRemote.playingSong(in: player) {
                updateSong(song, from: player)
            }
        }
    }

    private func updateSong(_ song: Song?, from player: MusicPlayer) {
        guard isMusicOn, song?.isPlaying == true || model.song?.player == player else { return }
        var song = song
        if let newSong = song, newSong.startPosition == nil {
            song?.startPosition = startPosition(of: newSong)
        }
        showSong(song)
    }

    private func showSong(_ song: Song?) {
        model.song = song
        updateExpandedSize()
        loadCover(for: song)
        settle()
        updateMood()
    }

    private func startPosition(of song: Song) -> TimeInterval {
        if song.isPlaying { return MusicRemote.position(in: song.player) }
        guard let current = model.song, song.isSameTrack(as: current) else { return 0 }
        return current.position(at: .now)
    }

    private func loadCover(for song: Song?) {
        guard let song else {
            coverTask?.cancel()
            coverSong = nil
            showCover(nil)
            return
        }
        guard !song.isSameTrack(as: coverSong) else { return }
        coverSong = song
        showCover(nil)
        coverTask?.cancel()
        coverTask = Task { [weak self] in
            let cover = await MusicRemote.cover(from: song.player)
            guard !Task.isCancelled else { return }
            self?.showCover(cover)
            if cover == nil {
                self?.coverSong = nil
            }
        }
    }

    private func showCover(_ cover: NSImage?) {
        model.cover = cover
        model.coverColor = cover?.albumColor
    }

    private func sendMusicCommand(_ command: MusicCommand) {
        guard let player = model.song?.player else { return }
        MusicRemote.send(command, to: player)
    }

    private func updateCalendar(_ status: CalendarStatus) {
        latestEvent = status.next
        monthEvents = status.month
        isCalendarAllowed = status.isAllowed
        showLatestEvent()
    }

    private func showMonth(_ month: CalendarMonth, day: Date) {
        model.month = month
        model.selectedDay = day
        monthEvents = []
        calendarMonitor?.show(month)
    }

    private func moveMonth(by months: Int) {
        let month = model.month.month(after: months)
        showMonth(month, day: month.contains(.now) ? Calendar.current.startOfDay(for: .now) : month.start)
    }

    private func showToday() {
        let month = CalendarMonth()
        let today = Calendar.current.startOfDay(for: .now)
        if model.month.start == month.start {
            model.selectedDay = today
        } else {
            showMonth(month, day: today)
        }
    }

    private func showLatestEvent() {
        let isJoined = latestEvent?.isSame(as: joinedEvent) == true
        model.nextEvent = Setting.events.isOn && !isJoined ? latestEvent : nil
        model.month.events = Setting.events.isOn ? monthEvents : []
        if !Setting.events.isOn {
            model.calendarProblem = "Calendar events are off in the settings"
        } else {
            model.calendarProblem = isCalendarAllowed ? nil : "Allow notchlet in Privacy & Security > Calendars"
        }
        settle()
    }

    private func joinMeeting(_ event: CalendarEvent) {
        guard let link = event.link else { return }
        NSWorkspace.shared.open(link)
        joinedEvent = event
        showLatestEvent()
    }

    private func settle() {
        if [.collapsed, .focus, .eventSoon, .music].contains(model.state) {
            setState(restingState)
        }
    }

    private func updateBattery(_ status: BatteryStatus?) {
        let wasUnplugged = model.battery?.isPluggedIn == false
        model.battery = status
        updateMood()
        if Setting.charging.isOn, wasUnplugged, status?.isPluggedIn == true {
            showBriefly(.charging, seconds: 3)
        }
    }

    private func startFocus(minutes: Int) {
        startSession(minutes: minutes, isBreak: false)
    }

    private func startSession(minutes: Int, isBreak: Bool) {
        let duration = minutes * 60
        model.focus = FocusSession(start: .now, end: .now + TimeInterval(duration), isBreak: isBreak)
        updateMood()
        focusTask?.cancel()
        focusTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            self?.finishSession()
        }
    }

    private func stopFocus() {
        focusTask?.cancel()
        model.focus = nil
        updateMood()
    }

    private func toggleAwake() {
        model.isAwake.toggle()
        keepAwake.set(model.isAwake)
    }

    private func toggleMirror() {
        if model.isMirrorOpen {
            closeMirror()
            return
        }
        showPage(.home)
        Task {
            let isReady = await camera.prepare()
            guard model.state == .expanded, model.page == .home, !model.isMirrorOpen else { return }
            if isReady { camera.start() }
            model.isCameraBlocked = !isReady
            model.isMirrorOpen = true
            updateExpandedSize()
        }
    }

    private func closeMirror() {
        guard model.isMirrorOpen else { return }
        camera.stop()
        model.isMirrorOpen = false
        updateExpandedSize()
    }

    private func finishSession() {
        let isBreak = model.focus?.isBreak == true
        model.focus = nil
        NSSound(named: "Glass")?.play()
        if !isBreak {
            FocusHistory.addSession()
            model.focusWeek = FocusHistory.lastWeek()
        }
        if !isBreak, BreakLength.minutes > 0 {
            startSession(minutes: BreakLength.minutes, isBreak: true)
        } else {
            updateMood()
        }
        showBriefly(isBreak ? .breakDone : .focusDone, seconds: 5)
    }

    private func showBriefly(_ state: IslandState, seconds: Int) {
        guard model.state != .expanded else { return }
        setState(state)
        briefTask?.cancel()
        briefTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled, let self, self.model.state == state else { return }
            self.setState(self.restingState)
        }
    }

    private func updateMood() {
        guard Setting.reactions.isOn else {
            mood = .normal
            return
        }
        mood = PetMood(
            isFocusing: model.focus?.isBreak == false,
            battery: model.battery,
            isMusicPlaying: model.song?.isPlaying == true
        )
    }

    var restingWidth: Double {
        switch restingState {
        case .music: model.musicSize.width
        case .focus, .eventSoon: model.wideSize.width
        default: model.collapsedSize.width
        }
    }

    private var restingState: IslandState {
        if model.focus != nil { return .focus }
        if model.nextEvent?.isSoon(at: .now) == true { return .eventSoon }
        return model.song?.isPlaying == true ? .music : .collapsed
    }

    private func closeForLock() {
        if model.state == .expanded {
            setState(restingState)
        }
    }

    private func updateHover() {
        guard let layout, !lockScreen.isShown else { return }
        let mouse = NSEvent.mouseLocation
        if layout.isMouseOnIsland(mouse, state: model.state) {
            lastPageSize = nil
            guard model.state != .expanded else { return }
            removeMissingFiles()
            model.focusWeek = FocusHistory.lastWeek()
            gitHubMonitor?.update()
            showToday()
            setState(.expanded)
            HoverFeel.play()
        } else if model.state == .expanded {
            if let lastPageSize, layout.isMouse(mouse, on: lastPageSize) { return }
            setState(restingState)
        }
    }

    private func setState(_ state: IslandState) {
        guard state != model.state else { return }
        model.state = state
        panel.ignoresMouseEvents = state != .expanded
        if state != .expanded {
            lastPageSize = nil
            model.pageOffset = 0
            closeMirror()
        }
    }
}
