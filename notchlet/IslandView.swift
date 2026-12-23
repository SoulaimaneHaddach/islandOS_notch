import SwiftUI

struct IslandView: View {
    let model: IslandModel
    let name = "soulaimane"

    private var size: CGSize {
        switch model.state {
        case .collapsed: model.collapsedSize
        case .charging: model.chargingSize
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
            .overlay(alignment: .top) { chargingContent }
            .clipShape(shape)
            .frame(width: size.width, height: size.height)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
            .animation(.smooth(duration: 0.35), value: model.state)
    }

    private var expandedContent: some View {
        HStack {
            TimelineView(.everyMinute) { context in
                Text(context.date, format: .dateTime.hour().minute())
            }
            Spacer()
            if let battery = model.battery {
                Text("\(battery.percent)%")
            }
        }
        .padding(.horizontal, 28)
        .font(.headline)
        .foregroundStyle(.white)
        .frame(width: model.expandedSize.width, height: IslandLayout.expandedContentHeight)
        .padding(.top, model.notchHeight)
        .opacity(model.state == .expanded ? 1 : 0)
    }

    private var chargingContent: some View {
        HStack {
            Image(systemName: "bolt.fill")
                .symbolEffect(.bounce, value: model.state)
            Spacer()
            if let battery = model.battery {
                Text("\(battery.percent)%")
            }
        }
        .padding(.horizontal, 20)
        .font(.headline)
        .foregroundStyle(.green)
        .frame(width: model.chargingSize.width, height: model.notchHeight)
        .opacity(model.state == .charging ? 1 : 0)
    }
}
