import Foundation

struct VividColor {
    let hue: Double
    let saturation: Double
    let brightness: Double

    init?(pixels: [UInt8]) {
        var groups = [(red: Double, green: Double, blue: Double, weight: Double)](repeating: (0, 0, 0, 0), count: 12)
        for start in stride(from: 0, to: pixels.count - 3, by: 4) {
            let red = Double(pixels[start]) / 255
            let green = Double(pixels[start + 1]) / 255
            let blue = Double(pixels[start + 2]) / 255
            let color = Self.convert(red: red, green: green, blue: blue)
            guard color.saturation > 0.25, color.brightness > 0.2 else { continue }
            let weight = color.saturation * color.brightness
            let group = min(Int(color.hue * 12), 11)
            groups[group].red += red * weight
            groups[group].green += green * weight
            groups[group].blue += blue * weight
            groups[group].weight += weight
        }
        guard let best = groups.max(by: { $0.weight < $1.weight }),
              best.weight > Double(pixels.count / 4) * 0.01 else { return nil }
        let color = Self.convert(
            red: best.red / best.weight,
            green: best.green / best.weight,
            blue: best.blue / best.weight
        )
        hue = color.hue
        saturation = min(color.saturation, 0.7)
        brightness = max(color.brightness, 0.95)
    }

    private static func convert(red: Double, green: Double, blue: Double) -> (hue: Double, saturation: Double, brightness: Double) {
        let high = max(red, green, blue)
        let range = high - min(red, green, blue)
        guard range > 0 else { return (0, 0, high) }
        let sector: Double
        if high == red {
            sector = (green - blue) / range
        } else if high == green {
            sector = (blue - red) / range + 2
        } else {
            sector = (red - green) / range + 4
        }
        return ((sector < 0 ? sector + 6 : sector) / 6, range / high, high)
    }
}
