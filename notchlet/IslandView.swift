import SwiftUI

struct IslandView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let model: IslandModel
    let startFocus: (Int) -> Void
    let stopFocus: () -> Void

    private var size: CGSize {
        switch model.state {
        case .collapsed: model.collapsedSize
        case .charging, .focus, .focusDone, .eventSoon: model.wideSize
        case .newSong: model.songSize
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
    }

    private var motion: Animation {
        if reduceMotion { return .easeInOut(duration: 0.2) }
        return model.state == .collapsed ? .smooth(duration: 0.35) : .spring(duration: 0.5, bounce: 0.25)
    }

    private var expandedContent: some View {
        VStack(spacing: 12) {
            HStack {
                ClockView()
                Spacer()
                if let battery = model.battery {
                    BatteryView(battery: battery)
                }
            }
            FocusControls(session: model.focus, start: startFocus, stop: stopFocus)
            if model.hasCalendarAccess {
                EventRow(event: model.nextEvent)
            }
        }
        .padding(.horizontal, 24)
        .foregroundStyle(.white)
        .frame(width: model.expandedSize.width, height: IslandLayout.expandedContentHeight)
        .padding(.top, model.notchHeight)
        .modifier(BlurIn(isVisible: model.state == .expanded))
    }

    private var songContent: some View {
        ZStack {
            if let song = model.song {
                SongRow(song: song)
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
            case .collapsed, .newSong, .expanded:
                EmptyView()
            }
        }
        .padding(.horizontal, 20)
        .font(.headline)
        .foregroundStyle(wideColor)
        .frame(width: model.wideSize.width, height: model.notchHeight)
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
