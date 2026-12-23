import SwiftUI

struct IslandView: View {
    let model: IslandModel
    let name = "soulaimane"
    let startFocus: (Int) -> Void
    let stopFocus: () -> Void

    private var size: CGSize {
        switch model.state {
        case .collapsed: model.collapsedSize
        case .charging, .focus, .focusDone: model.wideSize
        case .expanded: model.expandedSize
        }
    }

    private var cornerRadius: CGFloat {
        model.state == .expanded ? 28 : 10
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
            .animation(.smooth(duration: 0.35), value: model.state)
    }

    private var expandedContent: some View {
        VStack(spacing: 14) {
            HStack {
                TimelineView(.everyMinute) { context in
                    Text(context.date, format: .dateTime.hour().minute())
                }
                Spacer()
                if let battery = model.battery {
                    Text("\(battery.percent)%")
                        .foregroundStyle(battery.percent <= 20 ? .red : .white)
                }
            }
            FocusControls(session: model.focus, start: startFocus, stop: stopFocus)
            if model.hasCalendarAccess {
                EventRow(event: model.nextEvent)
            }
        }
        .padding(.horizontal, 28)
        .font(.headline)
        .foregroundStyle(.white)
        .frame(width: model.expandedSize.width, height: IslandLayout.expandedContentHeight)
        .padding(.top, model.notchHeight)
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
            case .collapsed, .expanded:
                EmptyView()
            }
        }
        .padding(.horizontal, 20)
        .font(.headline)
        .foregroundStyle(model.state == .focus ? .orange : .green)
        .frame(width: model.wideSize.width, height: model.notchHeight)
    }
}
