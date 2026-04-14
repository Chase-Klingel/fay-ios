@testable import fay

/// A test double for `AuthService`.
///
/// Configured at init time to either succeed with a token or throw a given error,
/// making test intent explicit without needing any networking infrastructure.
struct MockAuthService: AuthService {

    enum Behaviour {
        case success(AuthToken)
        case failure(Error)
    }

    let behaviour: Behaviour

    init(token: String = "test-token") {
        self.behaviour = .success(AuthToken(value: token))
    }

    init(error: Error) {
        self.behaviour = .failure(error)
    }

    func signIn(username: String, password: String) async throws -> AuthToken {
        switch behaviour {
        case .success(let token): return token
        case .failure(let error): throw error
        }
    }
}
