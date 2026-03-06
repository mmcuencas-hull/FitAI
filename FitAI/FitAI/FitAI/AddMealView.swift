import SwiftUI

struct AddMealView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: MealsViewModel

    /// Optional values to pre-fill the form (e.g. from photo + AI).
    let prefill: FoodAIResult?

    @State private var didApplyPrefill = false

    @State private var name = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var fat = ""
    @State private var carbs = ""
    @State private var mealType: String = "breakfast"   // NEW

    private var canSave: Bool {
        !calories.isEmpty && Decimal(string: calories) != nil &&
        !protein.isEmpty && Decimal(string: protein) != nil &&
        !fat.isEmpty && Decimal(string: fat) != nil &&
        !carbs.isEmpty && Decimal(string: carbs) != nil &&
        !viewModel.isSaving
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Meal") {
                    TextField("Name (optional)", text: $name)
                }

                Section("Meal type") {             // NEW SECTION
                    Picker("Meal type", selection: $mealType) {
                        Text("Breakfast").tag("breakfast")
                        Text("Lunch").tag("lunch")
                        Text("Dinner").tag("dinner")
                        Text("Snack").tag("snack")
                    }
                    .pickerStyle(.segmented)
                }

                Section("Macros") {
                    TextField("Calories", text: $calories)
                        .keyboardType(.numberPad)
                    TextField("Protein (g)", text: $protein)
                        .keyboardType(.decimalPad)
                    TextField("Fat (g)", text: $fat)
                        .keyboardType(.decimalPad)
                    TextField("Carbs (g)", text: $carbs)
                        .keyboardType(.decimalPad)
                }

                if let message = viewModel.errorMessage {
                    Section {
                        Text(message)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Add meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .disabled(viewModel.isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            await save()
                        }
                    }
                    .disabled(!canSave)
                }
            }
        }
        .onAppear {
            // Apply prefill once when the view first appears.
            guard !didApplyPrefill, let p = prefill else { return }
            didApplyPrefill = true
            if let cals = p.calories { calories = String(cals) }
            if let p = p.protein_g { protein = String(p) }
            if let f = p.fat_g { fat = String(f) }
            if let c = p.carbs_g { carbs = String(c) }
        }
    }

    private func save() async {
        guard let cal = Int(calories),
              let p = Decimal(string: protein),
              let f = Decimal(string: fat),
              let c = Decimal(string: carbs) else { return }
        await viewModel.addMeal(
            name: name.isEmpty ? nil : name,
            calories: cal,
            protein: p,
            fat: f,
            carbs: c,
            mealType: mealType          // NEW ARGUMENT
        )
        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
}

#Preview {
    AddMealView(viewModel: MealsViewModel(), prefill: nil)
}
