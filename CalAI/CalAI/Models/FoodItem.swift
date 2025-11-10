import Foundation

struct FoodItem: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var calories: Double // per 100g
    var protein: Double // per 100g
    var carbs: Double // per 100g
    var fat: Double // per 100g
    var fiber: Double? // per 100g

    init(id: UUID = UUID(), name: String, calories: Double, protein: Double = 0, carbs: Double = 0, fat: Double = 0, fiber: Double? = nil) {
        self.id = id
        self.name = name
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.fiber = fiber
    }
}
