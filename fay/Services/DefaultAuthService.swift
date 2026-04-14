//
//  DefaultAuthService.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

actor DefaultAuthService: AuthService {

    private let client: APIClient

    init(client: APIClient = APIClient()) {
        self.client = client
    }

    func signIn(username: String, password: String) async throws -> AuthToken {
        try await client.request(.signIn(username: username, password: password))
    }
}
