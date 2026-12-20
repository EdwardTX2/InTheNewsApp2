import Foundation

enum APIError: LocalizedError {
    case invalidResponse
    case badStatus(Int)
    case decoding(Error)
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The server sent an invalid response."
        case .badStatus(let code): return "The server returned an error (status \(code))."
        case .decoding: return "The data from the server could not be read."
        case .network(let error): return error.localizedDescription
        }
    }
}
