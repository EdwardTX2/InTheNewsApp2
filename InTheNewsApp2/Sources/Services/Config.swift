import Foundation

enum Config {
    /// Read from Info.plist key API_KEY, which is filled in from Secrets.xcconfig.
    static var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "API_KEY") as? String ?? ""
    }
}
