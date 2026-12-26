import ActivityKit
import Foundation

struct KeepAliveActivityAttributes: ActivityAttributes {
    // The widget runs in a separate process with its own language preferences.
    var languageCode: String?

    var locale: Locale {
        languageCode.map { Locale(identifier: $0) } ?? .current
    }

    enum Work: String, Codable, Hashable {
        case pairing, pairingSetup, pairingDevice, pairingConfirmation, appleTVCode, paired
        case jit, script, stoppingScript, finishingJIT, jitComplete, jitFailed, attachFailed, detachFailed
        case scriptFinished, scriptFailed, scriptStopped
        case location, route
        case vpnSetup, vpnConnect

        var titleKey: String {
            switch self {
            case .pairing: return "StikDebug pairing code"
            case .pairingSetup, .pairingDevice, .pairingConfirmation, .appleTVCode:
                return "Pairing device"
            case .paired: return "Successfully paired"
            case .jit: return "Enabling JIT"
            case .script: return "Running Script"
            case .stoppingScript: return "Stopping Script"
            case .finishingJIT: return "Finishing JIT"
            case .jitComplete: return "JIT request complete"
            case .jitFailed: return "JIT failed"
            case .attachFailed: return "Debugger attach unconfirmed"
            case .detachFailed: return "Detach unconfirmed"
            case .scriptFinished: return "Script finished"
            case .scriptFailed: return "Script failed"
            case .scriptStopped: return "Script stopped"
            case .location: return "Simulating location"
            case .route: return "Simulating route"
            case .vpnSetup: return "Set up Loopback VPN"
            case .vpnConnect: return "Connect Loopback VPN"
            }
        }

        var systemImage: String {
            switch self {
            case .pairing, .pairingSetup, .pairingDevice, .pairingConfirmation, .appleTVCode: return "link"
            case .paired, .jitComplete, .scriptFinished: return "checkmark.circle.fill"
            case .jitFailed, .attachFailed, .detachFailed, .scriptFailed: return "exclamationmark.circle.fill"
            case .jit, .finishingJIT: return "bolt.fill"
            case .script, .stoppingScript: return "terminal.fill"
            case .scriptStopped: return "stop.circle.fill"
            case .location: return "location.fill"
            case .route: return "point.topleft.down.curvedto.point.bottomright.up"
            case .vpnSetup, .vpnConnect: return "network"
            }
        }

        var detailKey: String? {
            switch self {
            case .pairingSetup:
                return "In Settings, go to Privacy & Security → Developer Mode."
            case .pairingConfirmation:
                return "Follow the prompts in Settings. Enter your device passcode there if asked."
            case .appleTVCode:
                return "Enter the code shown on your Apple TV in StikDebug."
            case .vpnSetup:
                return "Save and select loopback.yaml in Clash Mi. Enable the connection toggle, then return."
            case .vpnConnect:
                return "If needed, enable the connection toggle in Clash Mi, then return to StikDebug."
            case .route:
                return "View route progress and controls in the Live Activity."
            case .paired, .jitFailed, .attachFailed, .detachFailed, .scriptFailed, .scriptStopped:
                return "Return to StikDebug."
            case .jitComplete, .scriptFinished:
                return "You can now use the app."
            default:
                return nil
            }
        }

        var isComplete: Bool {
            switch self {
            case .paired, .jitComplete, .jitFailed, .attachFailed, .detachFailed, .scriptFinished, .scriptFailed, .scriptStopped: return true
            default: return false
            }
        }

        var isDebugging: Bool {
            switch self {
            case .jit, .script, .stoppingScript, .finishingJIT, .jitComplete, .jitFailed, .attachFailed, .detachFailed, .scriptFinished, .scriptFailed, .scriptStopped:
                return true
            default:
                return false
            }
        }

        var hasFailed: Bool {
            self == .jitFailed || self == .attachFailed || self == .detachFailed || self == .scriptFailed
        }
    }

    struct RouteMetrics: Codable, Hashable {
        let distance: Double
        let duration: TimeInterval
    }

    struct ContentState: Codable, Hashable {
        let work: Work
        let code: String?
        var detail: String? = nil
        var isPaused: Bool? = nil
        var routeProgress: Double? = nil
        var routeMetrics: RouteMetrics? = nil
    }
}
