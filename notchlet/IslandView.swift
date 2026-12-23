import SwiftUI

struct IslandView: View {
    let model: IslandModel
    let name = "soulaimane"

    private var size: CGSize {
        model.isExpanded ? model.expandedSize : model.collapsedSize
    }

    private var cornerRadius: CGFloat {
        model.isExpanded ? 28 : 10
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
            .overlay(alignment: .top) { content }
            .clipShape(shape)
            .frame(width: size.width, height: size.height)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
            .animation(.smooth(duration: 0.35), value: model.isExpanded)
    }

    private var content: some View {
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
        .opacity(model.isExpanded ? 1 : 0)
    }
}
