import Foundation
import IOKit.ps

struct BatteryStatus: Equatable {
    let percent: Int
    let isPluggedIn: Bool
}

@MainActor
final class BatteryMonitor {
    private let onChange: (BatteryStatus?) -> Void
    private var runLoopSource: CFRunLoopSource?

    init(onChange: @escaping (BatteryStatus?) -> Void) {
        self.onChange = onChange
    }

    func start() {
        let callback: IOPowerSourceCallbackType = { context in
            guard let context else { return }
            let monitor = Unmanaged<BatteryMonitor>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated { monitor.update() }
        }
        let context = Unmanaged.passUnretained(self).toOpaque()
        if let source = IOPSNotificationCreateRunLoopSource(callback, context)?.takeRetainedValue() {
            CFRunLoopAddSource(CFRunLoopGetMain(), source, .defaultMode)
            runLoopSource = source
        }
        update()
    }

    private func update() {
        onChange(readBattery())
    }

    private func readBattery() -> BatteryStatus? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return nil }
        for source in sources {
            guard let details = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  details[kIOPSTypeKey] as? String == kIOPSInternalBatteryType,
                  let current = details[kIOPSCurrentCapacityKey] as? Int,
                  let maximum = details[kIOPSMaxCapacityKey] as? Int,
                  maximum > 0 else { continue }
            let percent = Int((Double(current) / Double(maximum) * 100).rounded())
            let isPluggedIn = details[kIOPSPowerSourceStateKey] as? String == kIOPSACPowerValue
            return BatteryStatus(percent: percent, isPluggedIn: isPluggedIn)
        }
        return nil
    }
}
