//
//  APIClient.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import Foundation

/// A lightweight, generic `URLSession` wrapper that decodes JSON responses
/// into `Decodable` types and maps HTTP/network failures into `NetworkError`.
struct APIClient: Sendable {

    private let session: URLSession
    private let decoder: JSONDecoder

    /// Creates an `APIClient` with an optional custom session (useful in tests).
    init(session: URLSession = .shared) {
        self.session = session

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    /// Performs a network request, validates the HTTP status, and decodes the response.
    ///
    /// - Parameter endpoint: The `Endpoint` describing the request to make.
    /// - Returns: A decoded value of type `T`.
    /// - Throws: `NetworkError` on any failure.
    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        let urlRequest = try endpoint.urlRequest()

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch let urlError as URLError where urlError.code == .notConnectedToInternet {
            throw NetworkError.noConnection
        } catch {
            throw NetworkError.underlying(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.underlying(URLError(.badServerResponse))
        }

        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401:
            throw NetworkError.unauthorized
        default:
            throw NetworkError.server(statusCode: httpResponse.statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decoding(error)
        }
    }
}
