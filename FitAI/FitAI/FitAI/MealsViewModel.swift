import Foundation
import Supabase

/// Payload sent to Supabase when inserting a new meal. Uses snake_case for column names.
private struct InsertMealPayload: Encodable {
    let userId: UUID
    let name: String?
    let calories: Int
    let protein: Decimal
    let fat: Decimal
    let carbs: Decimal
    let source: String
    let mealType: String?          // NEW

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case name
        case calories
        case protein
        case fat
        case carbs
        case source
        case mealType = "meal_type"   // NEW
    }
}

@Observable
final class MealsViewModel {
    var meals: [Meal] = []
    var isLoading = false
    var errorMessage: String?
    var isSaving = false

    private let client = SupabaseClient.shared

    /// Load the current user's meals from Supabase (newest first).
    func loadMeals() async {
        guard let client else {
            errorMessage = "App not configured."
            return
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            meals = try await client
                .from("meals")
                .select()
                .order("logged_at", ascending: false)
                .execute()
                .value
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Insert a new meal for the current user. Call after sign-in.
    func addMeal(
        name: String?,
        calories: Int,
        protein: Decimal,
        fat: Decimal,
        carbs: Decimal,
        mealType: String?          // NEW PARAMETER
    ) async {
        guard let client else {
            errorMessage = "App not configured."
            return
        }
        guard let userId = try? await client.auth.session.user.id else {
            errorMessage = "Not signed in."
            return
        }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            let payload = InsertMealPayload(
                userId: userId,
                name: name?.isEmpty == true ? nil : name,
                calories: calories,
                protein: protein,
                fat: fat,
                carbs: carbs,
                source: "manual",
                mealType: mealType          // NEW
            )
            try await client.from("meals").insert(payload).execute()
            await loadMeals()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
