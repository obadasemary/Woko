import Foundation

/// Signals that a response's data was unexpectedly nil.
public struct NoDataError: Error {
    
    public init() { }
}

/// An unknown error
public struct UnknownError: Error {
    
    public init() { }
}

/// Signals that a response's status code was wrong.
public struct WrongStatusCodeError: Error {
    
    public let statusCode: Int
    public let response: HTTPURLResponse?
    public let responseBody: Data?
    
    public init(statusCode: Int, response: HTTPURLResponse?, responseBody: Data?) {
        self.statusCode = statusCode
        self.response = response
        self.responseBody = responseBody
    }
}
