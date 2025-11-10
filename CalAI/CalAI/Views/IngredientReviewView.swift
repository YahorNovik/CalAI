import SwiftUI

struct IngredientReviewView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State var ingredients: [Ingredient]
    let mealImage: UIImage?
    @State private var showAddIngredient = false
    @State private var editingIngredient: Ingredient?
    @State private var showConfirmation = false

    var totalCalories: Double {
        ingredients.reduce(0) { $0 + $1.totalCalories }
    }

    var totalProtein: Double {
        ingredients.reduce(0) { $0 + $1.totalProtein }
    }

    var totalCarbs: Double {
        ingredients.reduce(0) { $0 + $1.totalCarbs }
    }

    var totalFat: Double {
        ingredients.reduce(0) { $0 + $1.totalFat }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Meal image preview
                if let image = mealImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .clipped()
                }

                // Nutrition summary card
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Total Calories")
                                .font(.headline)
                            Text("\(Int(totalCalories)) kcal")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.blue)
                        }
                        Spacer()
                    }

                    HStack(spacing: 20) {
                        MacroView(title: "Protein", value: totalProtein, unit: "g", color: .red)
                        MacroView(title: "Carbs", value: totalCarbs, unit: "g", color: .orange)
                        MacroView(title: "Fat", value: totalFat, unit: "g", color: .purple)
                    }
                }
                .padding()
                .background(Color(.systemGray6))

                // Ingredients list
                List {
                    ForEach(ingredients) { ingredient in
                        IngredientRow(ingredient: ingredient, onEdit: {
                            editingIngredient = ingredient
                        }, onDelete: {
                            deleteIngredient(ingredient)
                        })
                    }

                    Button(action: {
                        showAddIngredient = true
                    }) {
                        Label("Add Ingredient", systemImage: "plus.circle.fill")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                }
                .listStyle(PlainListStyle())

                // Save button
                Button(action: {
                    saveMeal()
                }) {
                    Text("Save Meal")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(ingredients.isEmpty ? Color.gray : Color.blue)
                        .cornerRadius(12)
                }
                .disabled(ingredients.isEmpty)
                .padding()
            }
            .navigationTitle("Review Ingredients")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showAddIngredient) {
                AddIngredientView(ingredients: $ingredients)
            }
            .sheet(item: $editingIngredient) { ingredient in
                EditIngredientView(ingredient: ingredient, ingredients: $ingredients)
            }
            .alert("Meal Saved", isPresented: $showConfirmation) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your meal has been saved to history with \(Int(totalCalories)) calories.")
            }
        }
    }

    private func deleteIngredient(_ ingredient: Ingredient) {
        ingredients.removeAll { $0.id == ingredient.id }
    }

    private func saveMeal() {
        let imageData = mealImage?.jpegData(compressionQuality: 0.7)
        let meal = Meal(
            ingredients: ingredients,
            date: Date(),
            imageData: imageData
        )
        dataManager.saveMeal(meal)
        showConfirmation = true
    }
}

// MARK: - Ingredient Row

struct IngredientRow: View {
    let ingredient: Ingredient
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(ingredient.foodItem.name)
                        .font(.headline)
                    if ingredient.isRecognized {
                        Image(systemName: "sparkles")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }

                Text("\(Int(ingredient.weight))g • \(Int(ingredient.totalCalories)) kcal")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack(spacing: 12) {
                    NutrientTag(label: "P", value: ingredient.totalProtein, color: .red)
                    NutrientTag(label: "C", value: ingredient.totalCarbs, color: .orange)
                    NutrientTag(label: "F", value: ingredient.totalFat, color: .purple)
                }
            }

            Spacer()

            HStack(spacing: 8) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .foregroundColor(.blue)
                }
                .buttonStyle(BorderlessButtonStyle())

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(BorderlessButtonStyle())
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Macro View

struct MacroView: View {
    let title: String
    let value: Double
    let unit: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text("\(Int(value))\(unit)")
                .font(.headline)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Nutrient Tag

struct NutrientTag: View {
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        HStack(spacing: 2) {
            Text(label)
                .font(.caption2)
                .fontWeight(.bold)
            Text("\(Int(value))g")
                .font(.caption2)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(color.opacity(0.2))
        .foregroundColor(color)
        .cornerRadius(4)
    }
}
