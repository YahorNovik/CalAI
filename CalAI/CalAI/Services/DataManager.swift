import Foundation
import Combine

class DataManager: ObservableObject {
    @Published var meals: [Meal] = []
    @Published var currentMeal: Meal?

    private let mealsKey = "savedMeals"

    init() {
        loadMeals()
    }

    func saveMeal(_ meal: Meal) {
        meals.insert(meal, at: 0)
        saveMeals()
    }

    func deleteMeal(_ meal: Meal) {
        meals.removeAll { $0.id == meal.id }
        saveMeals()
    }

    func deleteMeal(at indexSet: IndexSet) {
        meals.remove(atOffsets: indexSet)
        saveMeals()
    }

    private func saveMeals() {
        if let encoded = try? JSONEncoder().encode(meals) {
            UserDefaults.standard.set(encoded, forKey: mealsKey)
        }
    }

    private func loadMeals() {
        if let data = UserDefaults.standard.data(forKey: mealsKey),
           let decoded = try? JSONDecoder().decode([Meal].self, from: data) {
            meals = decoded
        }
    }

    // Analytics methods
    func getMealsForDateRange(from startDate: Date, to endDate: Date) -> [Meal] {
        return meals.filter { meal in
            meal.date >= startDate && meal.date <= endDate
        }
    }

    func getTotalCalories(for date: Date) -> Double {
        let calendar = Calendar.current
        let mealsForDate = meals.filter { calendar.isDate($0.date, inSameDayAs: date) }
        return mealsForDate.reduce(0) { $0 + $1.totalCalories }
    }

    func getAverageCalories(days: Int) -> Double {
        let calendar = Calendar.current
        let today = Date()
        guard let startDate = calendar.date(byAdding: .day, value: -days, to: today) else { return 0 }

        let mealsInRange = getMealsForDateRange(from: startDate, to: today)
        guard !mealsInRange.isEmpty else { return 0 }

        let totalCalories = mealsInRange.reduce(0) { $0 + $1.totalCalories }
        return totalCalories / Double(days)
    }

    func getMostFrequentFoods(limit: Int = 10) -> [(String, Int)] {
        var foodCounts: [String: Int] = [:]

        for meal in meals {
            for ingredient in meal.ingredients {
                let foodName = ingredient.foodItem.name
                foodCounts[foodName, default: 0] += 1
            }
        }

        return foodCounts.sorted { $0.value > $1.value }
            .prefix(limit)
            .map { ($0.key, $0.value) }
    }
}
