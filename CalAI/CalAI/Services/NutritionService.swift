import Foundation

class NutritionService {
    static let shared = NutritionService()

    private init() {}

    // Search for food items in nutrition database
    func searchFood(query: String) async throws -> [FoodItem] {
        // TODO: Integrate with nutrition API (USDA FoodData Central, Nutritionix, etc.)
        // For now, returning mock data

        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000)

        // Mock search results based on common foods
        return searchMockDatabase(query: query)
    }

    // Get detailed nutrition info for a specific food
    func getFoodDetails(foodId: String) async throws -> FoodItem {
        // TODO: Fetch from actual API
        throw NSError(domain: "NotImplemented", code: -1)
    }

    // MARK: - Mock Database

    private func searchMockDatabase(query: String) -> [FoodItem] {
        let mockDatabase = createMockDatabase()
        let lowercaseQuery = query.lowercased()

        return mockDatabase.filter { food in
            food.name.lowercased().contains(lowercaseQuery)
        }
    }

    private func createMockDatabase() -> [FoodItem] {
        return [
            // Proteins
            FoodItem(name: "Grilled Chicken Breast", calories: 165, protein: 31, carbs: 0, fat: 3.6),
            FoodItem(name: "Salmon", calories: 208, protein: 20, carbs: 0, fat: 13),
            FoodItem(name: "Beef Steak", calories: 271, protein: 25, carbs: 0, fat: 19),
            FoodItem(name: "Eggs", calories: 155, protein: 13, carbs: 1.1, fat: 11),
            FoodItem(name: "Tofu", calories: 76, protein: 8, carbs: 1.9, fat: 4.8),

            // Carbs
            FoodItem(name: "White Rice", calories: 130, protein: 2.7, carbs: 28, fat: 0.3),
            FoodItem(name: "Brown Rice", calories: 111, protein: 2.6, carbs: 23, fat: 0.9),
            FoodItem(name: "Pasta", calories: 131, protein: 5, carbs: 25, fat: 1.1),
            FoodItem(name: "White Bread", calories: 265, protein: 9, carbs: 49, fat: 3.2),
            FoodItem(name: "Whole Wheat Bread", calories: 247, protein: 13, carbs: 41, fat: 3.4),
            FoodItem(name: "Oatmeal", calories: 68, protein: 2.4, carbs: 12, fat: 1.4),
            FoodItem(name: "Quinoa", calories: 120, protein: 4.4, carbs: 21, fat: 1.9),

            // Vegetables
            FoodItem(name: "Broccoli", calories: 34, protein: 2.8, carbs: 7, fat: 0.4, fiber: 2.6),
            FoodItem(name: "Spinach", calories: 23, protein: 2.9, carbs: 3.6, fat: 0.4, fiber: 2.2),
            FoodItem(name: "Carrots", calories: 41, protein: 0.9, carbs: 10, fat: 0.2, fiber: 2.8),
            FoodItem(name: "Tomatoes", calories: 18, protein: 0.9, carbs: 3.9, fat: 0.2, fiber: 1.2),
            FoodItem(name: "Bell Peppers", calories: 31, protein: 1, carbs: 6, fat: 0.3, fiber: 2.1),
            FoodItem(name: "Cucumber", calories: 16, protein: 0.7, carbs: 3.6, fat: 0.1, fiber: 0.5),
            FoodItem(name: "Lettuce", calories: 15, protein: 1.4, carbs: 2.9, fat: 0.2, fiber: 1.3),

            // Fruits
            FoodItem(name: "Apple", calories: 52, protein: 0.3, carbs: 14, fat: 0.2, fiber: 2.4),
            FoodItem(name: "Banana", calories: 89, protein: 1.1, carbs: 23, fat: 0.3, fiber: 2.6),
            FoodItem(name: "Orange", calories: 47, protein: 0.9, carbs: 12, fat: 0.1, fiber: 2.4),
            FoodItem(name: "Strawberries", calories: 32, protein: 0.7, carbs: 7.7, fat: 0.3, fiber: 2),
            FoodItem(name: "Blueberries", calories: 57, protein: 0.7, carbs: 14, fat: 0.3, fiber: 2.4),

            // Fats
            FoodItem(name: "Olive Oil", calories: 884, protein: 0, carbs: 0, fat: 100),
            FoodItem(name: "Butter", calories: 717, protein: 0.9, carbs: 0.1, fat: 81),
            FoodItem(name: "Avocado", calories: 160, protein: 2, carbs: 8.5, fat: 15, fiber: 6.7),
            FoodItem(name: "Almonds", calories: 579, protein: 21, carbs: 22, fat: 50, fiber: 12.5),
            FoodItem(name: "Peanut Butter", calories: 588, protein: 25, carbs: 20, fat: 50, fiber: 6),

            // Dairy
            FoodItem(name: "Milk (Whole)", calories: 61, protein: 3.2, carbs: 5, fat: 3.3),
            FoodItem(name: "Greek Yogurt", calories: 59, protein: 10, carbs: 3.6, fat: 0.4),
            FoodItem(name: "Cheddar Cheese", calories: 403, protein: 25, carbs: 1.3, fat: 33),

            // Fast Food
            FoodItem(name: "Hamburger", calories: 250, protein: 12, carbs: 30, fat: 9),
            FoodItem(name: "Pizza (Cheese)", calories: 266, protein: 11, carbs: 33, fat: 10),
            FoodItem(name: "French Fries", calories: 312, protein: 3.4, carbs: 41, fat: 15)
        ]
    }
}

// MARK: - API Configuration

struct NutritionAPIConfig {
    // USDA FoodData Central
    static let usdaAPIKey = "" // Your USDA API key
    static let usdaEndpoint = "https://api.nal.usda.gov/fdc/v1"

    // Nutritionix
    static let nutritionixAppID = "" // Your Nutritionix App ID
    static let nutritionixAppKey = "" // Your Nutritionix App Key
    static let nutritionixEndpoint = "https://trackapi.nutritionix.com/v2"
}
