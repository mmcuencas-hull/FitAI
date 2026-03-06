import Foundation
import UIKit

struct FoodAIResult: Decodable {
    let calories: Int?
    let protein_g: Double?
    let fat_g: Double?
    let carbs_g: Double?
}

enum FoodAIError: LocalizedError {
    case notConfigured
    case invalidImage
    case badResponse
    case server(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Food AI endpoint not configured."
        case .invalidImage:
            return "Could not prepare image for analysis."
        case .badResponse:
            return "Food AI returned an invalid response."
        case .server(let msg):
            return msg
        }
    }
}

/// Calls your Supabase Edge Function that talks to the ChatGPT API.
/// The function URL will look like:
/// https://YOUR_PROJECT_REF.functions.supabase.co/analyze-meals
struct FoodAIService {
    /// Set this once (for example in `FitAIApp`) after you deploy the function.
    static var endpointURL: URL?

    /// Send a meal photo to your backend and get back estimated macros.
    static func analyze(image: UIImage) async throws -> FoodAIResult {
        guard let endpoint = endpointURL,
              let anonKey = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
              !anonKey.isEmpty else {
            throw FoodAIError.notConfigured
        }

        guard let jpegData = image.jpegData(compressionQuality: 0.8) else {
            throw FoodAIError.invalidImage
        }

        let base64 = jpegData.base64EncodedString()

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        // Supabase Edge Functions expect the anon key as both Authorization and apikey headers.
        request.setValue("Bearer \(anonKey)", forHTTPHeaderField: "Authorization")
        request.setValue(anonKey, forHTTPHeaderField: "apikey")

        let body: [String: Any] = ["imageBase64": base64]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw FoodAIError.badResponse
        }
        guard (200...299).contains(http.statusCode) else {
            let msg = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw FoodAIError.server(msg)
        }

        // Some models wrap JSON in ```json fences or other text.
        // Be robust: grab everything between the first '{' and the last '}'.
        let rawString = String(data: data, encoding: .utf8) ?? "{}"
        let jsonString: String
        if let firstBrace = rawString.firstIndex(of: "{"),
           let lastBrace = rawString.lastIndex(of: "}") {
            let range = firstBrace...lastBrace
            jsonString = String(rawString[range])
        } else {
            jsonString = rawString
        }

        let decoder = JSONDecoder()
        do {
            return try decoder.decode(FoodAIResult.self, from: Data(jsonString.utf8))
        } catch {
            throw FoodAIError.server(jsonString)
        }
    }
}

