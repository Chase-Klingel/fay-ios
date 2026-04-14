//
//  NetworkError.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import Foundation

/// Typed errors surfaced from the network layer.
enum NetworkError: Error, LocalizedError {
    /// The server returned a 401 — the stored token is invalid or expired.
    case unauthorized
    /// The server returned a non-success status code.
    case server(statusCode: Int)
    /// The response body could not be decoded into the expected shape.
    case decoding(Error)
    /// No network connectivity.
    case noConnection
    /// Any other unexpected URLSession error.
    case underlying(Error)

    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Your session has expired. Please sign in again."
        case .server(let code):
            return "Server error (HTTP \(code)). Please try again."
        case .decoding:
            return "We received an unexpected response. Please try again."
        case .noConnection:
            return "No internet connection. Please check your network and try again."
        case .underlying(let error):
            return error.localizedDescription
        }
    }
}
