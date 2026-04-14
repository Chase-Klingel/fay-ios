//
//  Endpoint.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import Foundation

/// Represents every route in the Fay API.
enum Endpoint {
    /// `POST /signin` — exchanges credentials for a JWT.
    case signIn(username: String, password: String)
    /// `GET /appointments` — returns the authenticated user's appointments.
    case appointments(token: String)

    private static let baseURL = URL(string: "https://node-api-for-candidates.onrender.com")!

    /// Builds a fully configured `URLRequest` for this endpoint.
    func urlRequest() throws -> URLRequest {
        switch self {
        case .signIn(let username, let password):
            let url = Self.baseURL.appendingPathComponent("signin")
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(SignInBody(username: username, password: password))
            return request

        case .appointments(let token):
            let url = Self.baseURL.appendingPathComponent("appointments")
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            return request
        }
    }
}

// MARK: - Private request bodies

private struct SignInBody: Encodable {
    let username: String
    let password: String
}
