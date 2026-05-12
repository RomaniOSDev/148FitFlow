import Foundation

/// Central place for legal and web URLs used by Menu actions.
enum FitFlowExternalURL: String {
    case privacyPolicy = "https://www.termsfeed.com/live/7c1aca18-9190-4dc0-b620-b43fa77010de"
    case termsOfUse = "https://www.termsfeed.com/live/0de4c940-92d1-4d25-a1b0-862b08d27099"

    var url: URL? {
        URL(string: rawValue)
    }
}
