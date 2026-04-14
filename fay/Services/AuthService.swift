//
//  AuthService.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

protocol AuthService: Sendable {
    func signIn(username: String, password: String) async throws -> AuthToken
}
