//
//  ViewState.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

/// Represents the lifecycle of an async data-loading operation.
enum ViewState<T: Sendable>: Sendable {
    /// No load has been initiated yet.
    case idle
    /// A load is in flight.
    case loading
    /// The load completed successfully.
    case loaded(T)
    /// The load failed with an error.
    case failed(Error)

    // MARK: - Convenience accessors

    /// `true` while a network request is in flight.
    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    /// The successfully loaded value, or `nil` in any other state.
    var value: T? {
        if case .loaded(let value) = self { return value }
        return nil
    }

    /// The error from a failed load, or `nil` in any other state.
    var error: Error? {
        if case .failed(let error) = self { return error }
        return nil
    }
}
