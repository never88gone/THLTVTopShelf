import Foundation

/// Visual artwork theme identifiers for built-in Top Shelf items.
public enum THLTVTopShelfArtworkStyle: String, Codable, CaseIterable, Sendable {
    case auroraCinema
    case cyberNeon
    case midnightStar
    case warmLounge
    case minimalGeo
    case arcadePulse
    case oceanHorizon
    case goldenStage
    case emeraldForest
    case crimsonSpotlight
    case clockFlip
    case clockAnalog
    case clockCyber
    case clockCalendar

    /// Returns true when this style dynamically renders current system date/time on demand.
    public var isClockTheme: Bool {
        switch self {
        case .clockFlip, .clockAnalog, .clockCyber, .clockCalendar:
            return true
        default:
            return false
        }
    }
}
