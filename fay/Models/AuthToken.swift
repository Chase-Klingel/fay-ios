//
//  AuthToken.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

/// A value-type wrapper around the JWT returned by `POST /signin`.
struct AuthToken: Equatable, Sendable {
    let value: String
}

// MARK: - Decodable

extension AuthToken: Decodable {
    private enum CodingKeys: String, CodingKey {
        case value = "token"
    }
}
