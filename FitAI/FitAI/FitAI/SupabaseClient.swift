import Foundation
import Supabase

/// Reads Supabase URL and anon key from the app's Info.plist (filled from Supabase.xcconfig).
/// Use `shared` to access the client; call `checkConnection()` to verify connectivity.
enum SupabaseClient {
    static let shared: Supabase.SupabaseClient? = {
        guard let urlString = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
              !urlString.isEmpty,
              urlString.hasPrefix("http"),
              let url = URL(string: urlString),
              url.host != nil,
              let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
              !key.isEmpty else {
            return nil
        }
        return Supabase.SupabaseClient(supabaseURL: url, supabaseKey: key)
    }()

    /// Use this when shared == nil to show why config failed. Shown in the app UI.
    static var configurationFailureReason: String {
        guard let urlString = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String else {
            return "SUPABASE_URL missing in Info.plist (FitAI target → Info → Custom iOS Target Properties)"
        }
        if urlString.isEmpty { return "SUPABASE_URL is empty" }
        if urlString.hasPrefix("$(") { return "SUPABASE_URL not substituted — use real URL in Info.plist or fix xcconfig" }
        if !urlString.hasPrefix("http") { return "SUPABASE_URL must start with https://" }
        guard let url = URL(string: urlString) else { return "SUPABASE_URL is not a valid URL" }
        if url.host == nil { return "SUPABASE_URL has no host (check URL format)" }
        guard let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String else {
            return "SUPABASE_ANON_KEY missing in Info.plist (FitAI target → Info)"
        }
        if key.isEmpty { return "SUPABASE_ANON_KEY is empty" }
        if key.hasPrefix("$(") { return "SUPABASE_ANON_KEY not substituted — paste real key in Info.plist" }
        return "Config looks OK but client failed to init"
    }

    /// Tries to run a simple query against `connection_test` to verify the app can reach Supabase.
    /// Uses a direct HTTP request so we don't touch the client's auth (avoids the
    /// "auth.accessToken option... accessing supabase.auth is not possible" message in Phase 1).
    /// Create the table in Supabase SQL Editor (see PHASE1-SETUP.md) for this to succeed.
    static func checkConnection() async -> Result<Void, Error> {
        guard let urlString = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
              !urlString.isEmpty, urlString.hasPrefix("http"),
              let baseURL = URL(string: urlString), baseURL.host != nil,
              let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
              !key.isEmpty else {
            return .failure(ConnectionError.missingConfig)
        }
        let url = baseURL.appendingPathComponent("rest/v1/connection_test")
            .appending(queryItems: [URLQueryItem(name: "select", value: "message"), URLQueryItem(name: "limit", value: "1")])
        var request = URLRequest(url: url)
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.setValue(key, forHTTPHeaderField: "Apikey")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return .failure(ConnectionError.badResponse)
            }
            return .success(())
        } catch {
            return .failure(error)
        }
    }
}

enum ConnectionError: LocalizedError {
    case missingConfig
    case badResponse

    var errorDescription: String? {
        switch self {
        case .missingConfig:
            return "Supabase URL or key not set. Add Supabase.xcconfig and Info.plist keys."
        case .badResponse:
            return "Supabase responded with an error. Check the connection_test table and RLS (see PHASE1-SETUP.md)."
        }
    }
}
