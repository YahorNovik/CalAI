import Foundation
import UIKit

struct Meal: Identifiable, Codable {
    var id: UUID = UUID()
    var ingredients: [Ingredient]
    var date: Date
    var imageData: Data?
    var name: String?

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

    var totalWeight: Double {
        ingredients.reduce(0) { $0 + $1.weight }
    }

    init(id: UUID = UUID(), ingredients: [Ingredient] = [], date: Date = Date(), imageData: Data? = nil, name: String? = nil) {
        self.id = id
        self.ingredients = ingredients
        self.date = date
        self.imageData = imageData
        self.name = name
    }
}
