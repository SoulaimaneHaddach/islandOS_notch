import SwiftUI

struct IslandView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let model: IslandModel
    let startFocus: (Int) -> Void
    let stopFocus: () -> Void
    let sendMusicCommand: (MusicCommand) -> Void

    private var size: CGSize {
        switch model.state {
        case .collapsed: model.collapsedSize
        case .charging, .focus, .focusDone, .eventSoon: model.wideSize
        case .newSong: model.songSize
        case .music: model.musicSize
        case .expanded: model.expandedSize
        }
    }

    private var cornerRadius: CGFloat {
        switch model.state {
        case .expanded: 32
        case .newSong: 24
        default: 10
        }
    }

    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            bottomLeadingRadius: cornerRadius,
            bottomTrailingRadius: cornerRadius,
            style: .continuous
        )
    }

    var body: some View {
        shape
            .fill(.black)
            .overlay(alignment: .top) { expandedContent }
            .overlay(alignment: .top) { wideContent }
            .overlay(alignment: .top) { songContent }
            .clipShape(shape)
            .frame(width: size.width, height: size.height)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
            .animation(motion, value: model.state)
            .animation(motion, value: model.expandedSize)
    }

    private var motion: Animation {
        if reduceMotion { return .easeInOut(duration: 0.2) }
        switch model.state {
        case .collapsed, .focus, .eventSoon, .music: return .smooth(duration: 0.35)
        case .charging, .focusDone, .newSong, .expanded: return .spring(duration: 0.5, bounce: 0.25)
        }
    }

    private var expandedContent: some View {
        VStack(spacing: 12) {
            if let song = model.song {
                SongRow(song: song, cover: model.cover) {
                    MusicControls(isPlaying: song.isPlaying, send: sendMusicCommand)
                }
            }
            FocusControls(session: model.focus, start: startFocus, stop: stopFocus)
            if let event = model.nextEvent {
                EventRow(event: event)
            }
        }
        .padding(.horizontal, 24)
        .foregroundStyle(.white)
        .frame(width: model.expandedSize.width, height: model.expandedSize.height - model.notchHeight)
        .padding(.top, model.notchHeight)
        .modifier(BlurIn(isVisible: model.state == .expanded))
    }

    private var songContent: some View {
        ZStack {
            if let song = model.song {
                SongRow(song: song, cover: model.cover) {
                    SoundWave(isPlaying: song.isPlaying)
                        .font(.title3)
                }
            }
        }
        .padding(.horizontal, 20)
        .foregroundStyle(.white)
        .frame(width: model.songSize.width, height: IslandLayout.songContentHeight)
        .padding(.top, model.notchHeight)
        .modifier(BlurIn(isVisible: model.state == .newSong))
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
                Image(systemName: "timer")
                Spacer()
                if let focus = model.focus {
                    CountdownText(session: focus)
                }
            case .focusDone:
                Image(systemName: "checkmark.circle.fill")
                Spacer()
                Text("Done")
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
                SoundWave(isPlaying: true)
            case .collapsed, .newSong, .expanded:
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
        case .focus: .orange
        case .eventSoon: model.nextEvent?.color ?? .white
        default: .green
        }
    }
}
