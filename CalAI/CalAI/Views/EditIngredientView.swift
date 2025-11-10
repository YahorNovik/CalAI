import SwiftUI

struct EditIngredientView: View {
    @Environment(\.dismiss) var dismiss
    let ingredient: Ingredient
    @Binding var ingredients: [Ingredient]
    @State private var weight: String

    init(ingredient: Ingredient, ingredients: Binding<[Ingredient]>) {
        self.ingredient = ingredient
        self._ingredients = ingredients
        self._weight = State(initialValue: String(format: "%.0f", ingredient.weight))
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Food info
                VStack(spacing: 8) {
                    Text(ingredient.foodItem.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("\(Int(ingredient.foodItem.calories)) kcal per 100g")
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
                        ForEach([50, 100, 150, 200, 250, 300], id: \.self) { amount in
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
                                value: (ingredient.foodItem.calories * weightValue) / 100,
                                unit: "kcal",
                                color: .blue
                            )
                            NutritionInfoItem(
                                title: "Protein",
                                value: (ingredient.foodItem.protein * weightValue) / 100,
                                unit: "g",
                                color: .red
                            )
                            NutritionInfoItem(
                                title: "Carbs",
                                value: (ingredient.foodItem.carbs * weightValue) / 100,
                                unit: "g",
                                color: .orange
                            )
                            NutritionInfoItem(
                                title: "Fat",
                                value: (ingredient.foodItem.fat * weightValue) / 100,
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

                // Save button
                Button(action: saveChanges) {
                    Text("Save Changes")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(canSave ? Color.blue : Color.gray)
                        .cornerRadius(12)
                }
                .disabled(!canSave)
                .padding()
            }
            .navigationTitle("Edit Ingredient")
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

    private var canSave: Bool {
        guard let weightValue = Double(weight) else { return false }
        return weightValue > 0
    }

    private func saveChanges() {
        guard let weightValue = Double(weight),
              weightValue > 0,
              let index = ingredients.firstIndex(where: { $0.id == ingredient.id }) else {
            return
        }

        var updatedIngredient = ingredient
        updatedIngredient.weight = weightValue
        ingredients[index] = updatedIngredient
        dismiss()
    }
}
