import SwiftUI

/// Shows all logged meals grouped by date (newest first).
struct HistoryView: View {
    @Bindable var viewModel: MealsViewModel

    /// Groups meals by calendar day, newest first. Each tuple is (startOfDay, meals for that day).
    private var mealsByDate: [(date: Date, meals: [Meal])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: viewModel.meals) { meal in
            calendar.startOfDay(for: meal.loggedAt)
        }
        return grouped
            .map { (date: $0.key, meals: $0.value.sorted { $0.loggedAt > $1.loggedAt }) }
            .sorted { $0.date > $1.date }
    }

    private func sectionTitle(for date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            return date.formatted(date: .abbreviated, time: .omitted)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.meals.isEmpty {
                    ContentUnavailableView {
                        Label("Loading…", systemImage: "arrow.triangle.2.circlepath")
                    } description: {
                        Text("Fetching your meals.")
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let message = viewModel.errorMessage, viewModel.meals.isEmpty {
                    ContentUnavailableView {
                        Label("Couldn't load meals", systemImage: "exclamationmark.triangle")
                    } description: {
                        Text(message)
                    }
                } else if viewModel.meals.isEmpty {
                    ContentUnavailableView("No meals yet", systemImage: "fork.knife") {
                        Text("Log a meal from the Dashboard to see it here.")
                    }
                } else {
                    List {
                        ForEach(mealsByDate, id: \.date) { group in
                            Section(sectionTitle(for: group.date)) {
                                ForEach(group.meals) { meal in
                                    HistoryMealRow(meal: meal)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("History")
            .refreshable {
                await viewModel.loadMeals()
            }
        }
    }
}

private struct HistoryMealRow: View {
    let meal: Meal

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(meal.name ?? "Meal")
                    .font(.headline)
                Spacer()
                Text("\(meal.calories) cal")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            if let type = meal.mealType, !type.isEmpty {
                Text(type.capitalized)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                Text(meal.loggedAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("P: \(meal.protein) g · F: \(meal.fat) g · C: \(meal.carbs) g")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    HistoryView(viewModel: MealsViewModel())
}
