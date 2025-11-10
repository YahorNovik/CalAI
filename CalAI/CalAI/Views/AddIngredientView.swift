import SwiftUI

struct AddIngredientView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var ingredients: [Ingredient]
    @State private var searchQuery = ""
    @State private var searchResults: [FoodItem] = []
    @State private var isSearching = false
    @State private var selectedFood: FoodItem?
    @State private var weight: String = "100"

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchQuery, onSearch: performSearch)
                    .padding()

                if isSearching {
                    ProgressView("Searching...")
                        .padding()
                    Spacer()
                } else if let food = selectedFood {
                    // Weight input view
                    weightInputView(for: food)
                } else if searchResults.isEmpty && !searchQuery.isEmpty {
                    // No results
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("No results found")
                            .font(.headline)
                        Text("Try a different search term")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    Spacer()
                } else if !searchResults.isEmpty {
                    // Search results
                    List(searchResults) { food in
                        Button(action: {
                            selectedFood = food
                        }) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(food.name)
                                    .font(.headline)
                                Text("\(Int(food.calories)) kcal per 100g")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(PlainListStyle())
                } else {
                    // Initial state
                    VStack(spacing: 16) {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("Search for a food item")
                            .font(.headline)
                        Text("Type in the search bar above")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    Spacer()
                }
            }
            .navigationTitle("Add Ingredient")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func weightInputView(for food: FoodItem) -> some View {
        VStack(spacing: 24) {
            // Food info
            VStack(spacing: 8) {
                Text(food.name)
                    .font(.title2)
                    .fontWeight(.bold)
                Text("\(Int(food.calories)) kcal per 100g")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()

            // Weight input
            VStack(alignment: .leading, spacing: 8) {
                Text("Weight (grams)")
                    .font(.headline)

                HStack {
                    TextField("Weight", text: $weight)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(maxWidth: 120)

                    Text("g")
                        .foregroundColor(.secondary)
                }

                // Quick weight buttons
                HStack(spacing: 12) {
                    ForEach([50, 100, 150, 200], id: \.self) { amount in
                        Button(action: {
                            weight = "\(amount)"
                        }) {
                            Text("\(amount)g")
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                }
            }
            .padding()

            // Calculated nutrition
            if let weightValue = Double(weight), weightValue > 0 {
                VStack(spacing: 12) {
                    Text("Nutritional Information")
                        .font(.headline)

                    HStack(spacing: 20) {
                        NutritionInfoItem(
                            title: "Calories",
                            value: (food.calories * weightValue) / 100,
                            unit: "kcal",
                            color: .blue
                        )
                        NutritionInfoItem(
                            title: "Protein",
                            value: (food.protein * weightValue) / 100,
                            unit: "g",
                            color: .red
                        )
                        NutritionInfoItem(
                            title: "Carbs",
                            value: (food.carbs * weightValue) / 100,
                            unit: "g",
                            color: .orange
                        )
                        NutritionInfoItem(
                            title: "Fat",
                            value: (food.fat * weightValue) / 100,
                            unit: "g",
                            color: .purple
                        )
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
            }

            Spacer()

            // Add button
            Button(action: addIngredient) {
                Text("Add to Meal")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(canAdd ? Color.blue : Color.gray)
                    .cornerRadius(12)
            }
            .disabled(!canAdd)
            .padding()
        }
    }

    private var canAdd: Bool {
        guard let weightValue = Double(weight) else { return false }
        return weightValue > 0
    }

    private func performSearch() {
        guard !searchQuery.isEmpty else { return }

        isSearching = true
        Task {
            do {
                let results = try await NutritionService.shared.searchFood(query: searchQuery)
                await MainActor.run {
                    searchResults = results
                    isSearching = false
                }
            } catch {
                await MainActor.run {
                    searchResults = []
                    isSearching = false
                }
            }
        }
    }

    private func addIngredient() {
        guard let food = selectedFood,
              let weightValue = Double(weight),
              weightValue > 0 else { return }

        let ingredient = Ingredient(
            foodItem: food,
            weight: weightValue,
            isRecognized: false
        )
        ingredients.append(ingredient)
        dismiss()
    }
}

// MARK: - Search Bar

struct SearchBar: View {
    @Binding var text: String
    var onSearch: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)

            TextField("Search food...", text: $text, onCommit: onSearch)
                .textFieldStyle(PlainTextFieldStyle())

            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// MARK: - Nutrition Info Item

struct NutritionInfoItem: View {
    let title: String
    let value: Double
    let unit: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text("\(Int(value))")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
            Text(unit)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
