import SwiftUI

struct IslandView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let model: IslandModel
    let name = "soulaimane"
    let startFocus: (Int) -> Void
    let stopFocus: () -> Void

    private var size: CGSize {
        switch model.state {
        case .collapsed: model.collapsedSize
        case .charging, .focus, .focusDone, .eventSoon: model.wideSize
        case .expanded: model.expandedSize
        }
    }

    private var cornerRadius: CGFloat {
        model.state == .expanded ? 32 : 10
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
        .scaleEffect(model.state == .expanded || reduceMotion ? 1 : 0.9, anchor: .top)
        .blur(radius: model.state == .expanded || reduceMotion ? 0 : 12)
        .opacity(model.state == .expanded ? 1 : 0)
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
            case .collapsed, .expanded:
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
