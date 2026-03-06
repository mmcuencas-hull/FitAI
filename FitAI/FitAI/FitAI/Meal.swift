import Foundation

/// One row from the `meals` table. Used when loading the list from Supabase.
struct Meal: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let loggedAt: Date
    var name: String?
    var calories: Int
    var protein: Decimal
    var fat: Decimal
    var carbs: Decimal
    var source: String?
    var photoUrl: String?
    var mealType: String?    // NEW

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case loggedAt = "logged_at"
        case name
        case calories
        case protein
        case fat
        case carbs
        case source
        case photoUrl = "photo_url"
        case mealType = "meal_type"   // NEW
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        userId = try c.decode(UUID.self, forKey: .userId)
        name = try c.decodeIfPresent(String.self, forKey: .name)
        calories = try c.decode(Int.self, forKey: .calories)
        protein = try c.decode(Decimal.self, forKey: .protein)
        fat = try c.decode(Decimal.self, forKey: .fat)
        carbs = try c.decode(Decimal.self, forKey: .carbs)
        source = try c.decodeIfPresent(String.self, forKey: .source)
        photoUrl = try c.decodeIfPresent(String.self, forKey: .photoUrl)
        let dateStr = try c.decode(String.self, forKey: .loggedAt)
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        loggedAt = formatter.date(from: dateStr)
            ?? ISO8601DateFormatter().date(from: dateStr)
            ?? Date()
    }
}
