import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedMeal: Meal?

    private var groupedMeals: [Date: [Meal]] {
        Dictionary(grouping: dataManager.meals) { meal in
            Calendar.current.startOfDay(for: meal.date)
        }
    }

    private var sortedDates: [Date] {
        groupedMeals.keys.sorted(by: >)
    }

    var body: some View {
        NavigationView {
            Group {
                if dataManager.meals.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(sortedDates, id: \.self) { date in
                            Section(header: sectionHeader(for: date)) {
                                if let meals = groupedMeals[date] {
                                    ForEach(meals.sorted(by: { $0.date > $1.date })) { meal in
                                        Button(action: {
                                            selectedMeal = meal
                                        }) {
                                            HistoryMealRow(meal: meal)
                                        }
                                    }
                                    .onDelete { indexSet in
                                        deleteMeals(at: indexSet, for: date)
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(InsetGroupedListStyle())
                }
            }
            .navigationTitle("History")
            .sheet(item: $selectedMeal) { meal in
                MealDetailView(meal: meal)
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray.fill")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            Text("No Meal History")
                .font(.title2)
                .fontWeight(.bold)
            Text("Your meal history will appear here")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private func sectionHeader(for date: Date) -> some View {
        let calendar = Calendar.current
        let isToday = calendar.isDateInToday(date)
        let isYesterday = calendar.isDateInYesterday(date)

        let dateString: String
        if isToday {
            dateString = "Today"
        } else if isYesterday {
            dateString = "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            dateString = formatter.string(from: date)
        }

        let meals = groupedMeals[date] ?? []
        let totalCalories = meals.reduce(0) { $0 + $1.totalCalories }

        return HStack {
            Text(dateString)
            Spacer()
            Text("\(Int(totalCalories)) kcal")
                .font(.subheadline)
                .foregroundColor(.blue)
        }
    }

    private func deleteMeals(at indexSet: IndexSet, for date: Date) {
        guard let meals = groupedMeals[date] else { return }
        let sortedMeals = meals.sorted(by: { $0.date > $1.date })

        for index in indexSet {
            if index < sortedMeals.count {
                dataManager.deleteMeal(sortedMeals[index])
            }
        }
    }
}

// MARK: - History Meal Row

struct HistoryMealRow: View {
    let meal: Meal

    var body: some View {
        HStack(spacing: 16) {
            // Meal image or placeholder
            if let imageData = meal.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 60, height: 60)
                    .clipped()
                    .cornerRadius(8)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray5))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "fork.knife")
                            .foregroundColor(.secondary)
                    )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(meal.date, style: .time)
                    .font(.headline)

                HStack(spacing: 8) {
                    Label("\(Int(meal.totalCalories))", systemImage: "flame.fill")
                        .font(.subheadline)
                        .foregroundColor(.orange)

                    Label("\(meal.ingredients.count)", systemImage: "list.bullet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Meal Detail View

struct MealDetailView: View {
    @Environment(\.dismiss) var dismiss
    let meal: Meal

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Meal image
                    if let imageData = meal.imageData,
                       let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 250)
                            .clipped()
                    }

                    VStack(spacing: 16) {
                        // Date and time
                        VStack(spacing: 4) {
                            Text(meal.date, style: .date)
                                .font(.headline)
                            Text(meal.date, style: .time)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        // Nutrition summary
                        VStack(spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Total Calories")
                                        .font(.headline)
                                    Text("\(Int(meal.totalCalories)) kcal")
                                        .font(.system(size: 36, weight: .bold))
                                        .foregroundColor(.blue)
                                }
                                Spacer()
                            }

                            HStack(spacing: 20) {
                                MacroView(title: "Protein", value: meal.totalProtein, unit: "g", color: .red)
                                MacroView(title: "Carbs", value: meal.totalCarbs, unit: "g", color: .orange)
                                MacroView(title: "Fat", value: meal.totalFat, unit: "g", color: .purple)
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)

                        // Ingredients list
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Ingredients")
                                .font(.title3)
                                .fontWeight(.bold)

                            ForEach(meal.ingredients) { ingredient in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(ingredient.foodItem.name)
                                            .font(.headline)
                                        Text("\(Int(ingredient.weight))g • \(Int(ingredient.totalCalories)) kcal")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Meal Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
