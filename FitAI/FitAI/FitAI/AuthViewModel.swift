import Foundation
import Supabase

/// Handles sign up, sign in, sign out, and the current session for FitAI.
@Observable
final class AuthViewModel {
    var currentSession: Session?
    var isLoading = false
    var errorMessage: String?

    private let client = SupabaseClient.shared

    init() {
        Task { await refreshSession() }
    }

    /// Load the current session (e.g. on launch or after auth changes).
    func refreshSession() async {
        guard let client else { return }
        do {
            currentSession = try await client.auth.session
        } catch {
            currentSession = nil
        }
    }

    /// Sign up with email and password.
    func signUp(email: String, password: String) async {
        guard let client else {
            errorMessage = "App not configured."
            return
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            _ = try await client.auth.signUp(email: email, password: password)
            await refreshSession()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Sign in with email and password.
    func signIn(email: String, password: String) async {
        guard let client else {
            errorMessage = "App not configured."
            return
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            _ = try await client.auth.signIn(email: email, password: password)
            await refreshSession()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Sign out the current user.
    func signOut() async {
        guard let client else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await client.auth.signOut()
            currentSession = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var isSignedIn: Bool { currentSession != nil }
}
