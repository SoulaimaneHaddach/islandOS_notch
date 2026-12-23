import AVFoundation
import SwiftUI

struct IslandView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let model: IslandModel
    let cameraPreview: AVCaptureVideoPreviewLayer
    let startFocus: (Int) -> Void
    let stopFocus: () -> Void
    let toggleAwake: () -> Void
    let toggleMirror: () -> Void
    let sendMusicCommand: (MusicCommand) -> Void
    let moveFileDrag: () -> Void
    let removeFiles: ([URL]) -> Void
    let openSettings: () -> Void
    let selectDay: (Date) -> Void
    let moveMonth: (Int) -> Void
    let showToday: () -> Void
    let joinMeeting: (CalendarEvent) -> Void
    let showPage: (IslandPage) -> Void
    let copyAgain: (CopiedText) -> Void

    private var size: CGSize {
        switch model.state {
        case .collapsed: model.collapsedSize
        case .charging, .focus, .focusDone, .breakDone, .eventSoon: model.wideSize
        case .music: model.musicSize
        case .expanded: model.expandedSize
        }
    }

    private var shape: IslandShape {
        switch model.state {
        case .collapsed: IslandShape(topRadius: 0, bottomRadius: 10)
        case .charging, .focus, .focusDone, .breakDone, .eventSoon, .music: IslandShape(topRadius: 8, bottomRadius: 12)
        case .expanded: IslandShape(topRadius: 18, bottomRadius: 36)
        }
    }

    var body: some View {
        shape
            .fill(.black)
            .overlay(alignment: .top) { expandedContent }
            .overlay(alignment: .top) { wideContent }
            .clipShape(shape)
            .frame(width: size.width, height: size.height)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
            .animation(motion, value: model.state)
            .animation(motion, value: model.expandedSize)
            .animation(.smooth, value: model.coverColor)
    }

    private var motion: Animation {
        if reduceMotion { return .easeInOut(duration: 0.2) }
        switch model.state {
        case .collapsed, .focus, .eventSoon, .music: return .smooth(duration: 0.35)
        case .charging, .focusDone, .breakDone, .expanded: return .spring(duration: 0.5, bounce: 0.25)
        }
    }

    private var expandedContent: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(model.pages, id: \.self) { page in
                content(of: page)
                    .padding(.horizontal, 24)
                    .frame(width: model.expandedSize.width, height: height(of: page))
                    .geometryGroup()
                    .allowsHitTesting(page == model.page)
                    .accessibilityHidden(page != model.page)
            }
        }
        .offset(x: pagesOffset)
        .foregroundStyle(.white)
        .frame(width: model.expandedSize.width, alignment: .leading)
        .padding(.top, model.notchHeight)
        .overlay(alignment: .topLeading) {
            PageButtons(pages: model.pages, current: model.page, show: showPage)
                .frame(height: model.notchHeight)
                .padding(.leading, 14)
        }
        .overlay(alignment: .topTrailing) {
            CornerButtons(
                isAwake: model.isAwake,
                isMirrorOpen: model.isMirrorOpen,
                toggleAwake: toggleAwake,
                toggleMirror: toggleMirror,
                openSettings: openSettings
            )
            .frame(height: model.notchHeight)
            .padding(.trailing, 14)
        }
        .modifier(BlurIn(isVisible: model.state == .expanded))
    }

    private var pagesOffset: CGFloat {
        let index = model.pages.firstIndex(of: model.page) ?? 0
        return model.pageOffset - CGFloat(index) * model.expandedSize.width
    }

    private func height(of page: IslandPage) -> CGFloat {
        IslandLayout.height(of: page, showsMirror: model.isMirrorOpen, showsShelf: model.showsShelf)
    }

    @ViewBuilder
    private func content(of page: IslandPage) -> some View {
        switch page {
        case .home:
            home
        case .copied:
            CopiedPage(copied: model.copied, isBlocked: model.isCopyBlocked, copy: copyAgain)
        case .focus:
            focus
        case .calendar:
            calendar
        case .gitHub:
            GitHubView(state: model.gitHub, isNextToSong: false)
        }
    }

    private var home: some View {
        VStack(spacing: 12) {
            HStack(spacing: 20) {
                if model.isMirrorOpen {
                    mirror
                } else if let song = model.song {
                    SongPanel(song: song, cover: model.cover, color: model.coverColor, send: sendMusicCommand)
                }
                if model.song != nil {
                    divider
                    songNeighbor
                        .frame(width: IslandLayout.songNeighborWidth)
                } else if !model.isMirrorOpen {
                    songNeighbor
                }
            }
            if model.showsShelf {
                FileShelf(
                    files: model.files,
                    isDropping: model.isDroppingFile,
                    onDragMove: moveFileDrag,
                    remove: { removeFiles([$0]) },
                    clear: { removeFiles(model.files) }
                )
            }
        }
        .padding(.bottom, model.showsShelf ? 14 : 0)
    }

    @ViewBuilder
    private var songNeighbor: some View {
        if model.canJoinMeeting, let event = model.nextEvent {
            SoonMeeting(event: event) { joinMeeting(event) }
        } else if model.showsGitHubAtHome {
            GitHubView(state: model.gitHub, isNextToSong: model.song != nil)
        } else {
            focus
        }
    }

    private var focus: some View {
        FocusPage(session: model.focus, week: model.focusWeek, start: startFocus, stop: stopFocus)
    }

    private var calendar: some View {
        CalendarPage(
            month: model.month,
            selectedDay: model.selectedDay,
            problem: model.calendarProblem,
            select: selectDay,
            moveMonth: moveMonth,
            showToday: showToday,
            join: joinMeeting
        )
    }

    private var mirror: some View {
        MirrorView(preview: cameraPreview, isBlocked: model.isCameraBlocked)
            .transition(.opacity)
    }

    private var divider: some View {
        Capsule()
            .fill(.white.opacity(0.2))
            .frame(width: 1, height: 74)
    }

    private var wideContent: some View {
        HStack {
            switch model.state {
            case .charging:
                Image(systemName: "bolt.fill")
                    .symbolEffect(.pulse)
                Spacer()
                if let battery = model.battery {
                    Text("\(battery.percent)%")
                }
            case .focus:
                Image(systemName: model.focus?.isBreak == true ? "leaf.fill" : "timer")
                Spacer()
                if let focus = model.focus {
                    CountdownText(session: focus, isRolling: false)
                }
            case .focusDone:
                Image(systemName: "checkmark.circle.fill")
                Spacer()
                Text("Done")
            case .breakDone:
                Image(systemName: "timer")
                Spacer()
                Text("Ready")
            case .eventSoon:
                Image(systemName: "calendar")
                Spacer()
                if let event = model.nextEvent {
                    TimelineView(.everyMinute) { context in
                        let minutes = event.minutesUntilStart(from: context.date)
                        Text(minutes == 0 ? "now" : "\(minutes) min")
                    }
                }
            case .music:
                if let song = model.song {
                    SongCover(cover: model.cover, player: song.player, size: 22)
                }
                Spacer()
                SoundWave(isPlaying: true, color: model.coverColor ?? .pink)
            case .collapsed, .expanded:
                EmptyView()
            }
        }
        .padding(.horizontal, 12)
        .font(.headline)
        .foregroundStyle(wideColor)
        .frame(width: model.state == .music ? model.musicSize.width : model.wideSize.width, height: model.notchHeight)
        .id(model.state)
        .transition(reduceMotion ? AnyTransition.opacity : AnyTransition(.blurReplace))
    }

    private var wideColor: Color {
        switch model.state {
        case .focus: model.focus?.isBreak == true ? .mint : .orange
        case .breakDone: .orange
        case .eventSoon: model.nextEvent?.color ?? .white
        default: .green
        }
    }
}
