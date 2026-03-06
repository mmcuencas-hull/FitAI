
import SwiftUI
import Supabase
import Auth

/// Main app content when the user is signed in: dashboard-style view.
struct MainAppView: View {
    @Bindable var auth: AuthViewModel
    @State private var mealsVM = MealsViewModel()
    @State private var showAddMeal = false
    @State private var showPhotoLog = false
    @State private var photoPrefill: FoodAIResult?

    // MARK: - Computed data

    private var todayMeals: [Meal] {
        let calendar = Calendar.current
        return mealsVM.meals.filter { calendar.isDateInToday($0.loggedAt) }
    }

    private var todayCalories: Int {
        todayMeals.reduce(0) { $0 + $1.calories }
    }

    private var todayProtein: Double {
        todayMeals.reduce(0) { $0 + (Double(truncating: $1.protein as NSNumber)) }
    }

    private var todayCarbs: Double {
        todayMeals.reduce(0) { $0 + (Double(truncating: $1.carbs as NSNumber)) }
    }

    private var todayFat: Double {
        todayMeals.reduce(0) { $0 + (Double(truncating: $1.fat as NSNumber)) }
    }

    // Simple goal values to match the mock
    private let calorieGoal: Double = 2000
    private let proteinGoal: Double = 150
    private let carbGoal: Double = 250
    private let fatGoal: Double = 67

    // MARK: - Body

    var body: some View {
        TabView {
            // Dashboard tab
            NavigationStack {
                ZStack(alignment: .topTrailing) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            headerSection
                            todaysProgressSection
                            macroCardsSection
                            quickActionsSection
                            recentMealsSection
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                        .padding(.bottom, 32)
                    }

                    // Sign out button in the corner
                    Button {
                        Task { await auth.signOut() }
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .padding(10)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 12)
                }
                .background(Color(.systemGroupedBackground))
            }
            .tabItem {
                Label("Dashboard", systemImage: "chart.bar")
            }

            // History tab — all meals grouped by date
            HistoryView(viewModel: mealsVM)
                .tabItem {
                    Label("History", systemImage: "list.bullet")
                }
        }
        .sheet(isPresented: $showAddMeal) {
            AddMealView(viewModel: mealsVM, prefill: photoPrefill)
        }
        .sheet(isPresented: $showPhotoLog) {
            PhotoLogView { result in
                photoPrefill = result
                showPhotoLog = false
                showAddMeal = true
            }
        }
        .task {
            await mealsVM.loadMeals()
        }
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Dashboard")
                .font(.largeTitle.bold())

            Text("Good morning!")
                .font(.title3.weight(.semibold))

            if let email = auth.currentSession?.user.email {
                Text("Welcome back, \(email)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var todaysProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Progress")
                    .font(.headline)
                Spacer()
                Text("Calories")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .bottom) {
                Text("\(todayCalories)")
                    .font(.title2.bold())
                Text("/ \(Int(calorieGoal)) kcal")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geo in
                let progress = min(max(Double(todayCalories) / calorieGoal, 0), 1)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray5))
                        .frame(height: 10)

                    Capsule()
                        .fill(LinearGradient(
                            colors: [Color(red: 0.15, green: 0.6, blue: 1.0),
                                     Color(red: 0.2, green: 0.8, blue: 0.6)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .frame(width: geo.size.width * progress, height: 10)
                }
            }
            .frame(height: 10)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
    }

    private var macroCardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Macros")
                .font(.headline)

            HStack(spacing: 12) {
                MacroCardView(
                    title: "Protein",
                    value: todayProtein,
                    goal: proteinGoal,
                    unit: "g",
                    accentColor: Color(red: 1.0, green: 0.75, blue: 0.75)
                )
                MacroCardView(
                    title: "Carbs",
                    value: todayCarbs,
                    goal: carbGoal,
                    unit: "g",
                    accentColor: Color(red: 0.8, green: 0.9, blue: 1.0)
                )
                MacroCardView(
                    title: "Fat",
                    value: todayFat,
                    goal: fatGoal,
                    unit: "g",
                    accentColor: Color(red: 0.8, green: 1.0, blue: 0.8)
                )
            }
        }
    }

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)

            HStack(spacing: 12) {
                QuickActionButton(
                    title: "Log Meal",
                    systemImage: "plus.circle.fill",
                    tint: Color.blue.opacity(0.15),
                    iconColor: .blue
                ) {
                    showAddMeal = true
                }

                QuickActionButton(
                    title: "Take Photo",
                    systemImage: "camera.fill",
                    tint: Color.green.opacity(0.15),
                    iconColor: .green
                ) {
                    showPhotoLog = true
                }
            }
        }
    }

    private var recentMealsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Meals")
                    .font(.headline)
                Spacer()
            }

            if mealsVM.isLoading && mealsVM.meals.isEmpty {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("Loading…")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            } else if let message = mealsVM.errorMessage, mealsVM.meals.isEmpty {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else if mealsVM.meals.isEmpty {
                Text("No meals yet. Use Quick Actions to log your first meal.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 8) {
                    ForEach(mealsVM.meals.prefix(3)) { meal in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(meal.name ?? "Meal")
                                    .font(.subheadline.weight(.semibold))
                                Text("\(meal.calories) cal · P: \(meal.protein) g · F: \(meal.fat) g · C: \(meal.carbs) g")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(.secondarySystemBackground))
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Components

private struct MacroCardView: View {
    let title: String
    let value: Double
    let goal: Double
    let unit: String
    let accentColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(String(format: "%.0f", value))
                .font(.title3.bold())

            Text("of \(Int(goal)) \(unit)")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(accentColor.opacity(0.5))
        )
    }
}

private struct QuickActionButton: View {
    let title: String
    let systemImage: String
    let tint: Color
    let iconColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 32, height: 32)
                    Image(systemName: systemImage)
                        .foregroundStyle(iconColor)
                        .font(.system(size: 16, weight: .semibold))
                }

                Text(title)
                    .font(.subheadline.weight(.semibold))

                Spacer()
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.systemBackground))
            )
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(tint)
        )
    }
}

#Preview {
    MainAppView(auth: AuthViewModel())
}
