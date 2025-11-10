import Foundation

struct Ingredient: Identifiable, Codable {
    var id: UUID = UUID()
    var foodItem: FoodItem
    var weight: Double // in grams
    var isRecognized: Bool // true if recognized by AI, false if manually added

    var totalCalories: Double {
        (foodItem.calories * weight) / 100.0
    }

    var totalProtein: Double {
        (foodItem.protein * weight) / 100.0
    }

    var totalCarbs: Double {
        (foodItem.carbs * weight) / 100.0
    }

    var totalFat: Double {
        (foodItem.fat * weight) / 100.0
    }

    init(id: UUID = UUID(), foodItem: FoodItem, weight: Double, isRecognized: Bool = true) {
        self.id = id
        self.foodItem = foodItem
        self.weight = weight
        self.isRecognized = isRecognized
    }
}
