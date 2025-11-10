import SwiftUI
import Charts

struct AnalyticsView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedTimeRange: TimeRange = .week

    enum TimeRange: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case threeMonths = "3 Months"

        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .threeMonths: return 90
            }
        }
    }

    private var dailyCalories: [(Date, Double)] {
        let calendar = Calendar.current
        let today = Date()
        let days = selectedTimeRange.days

        return (0..<days).map { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else {
                return (today, 0.0)
            }
            let calories = dataManager.getTotalCalories(for: date)
            return (date, calories)
        }.reversed()
    }

    private var averageCalories: Double {
        dataManager.getAverageCalories(days: selectedTimeRange.days)
    }

    private var totalMeals: Int {
        let calendar = Calendar.current
        let today = Date()
        guard let startDate = calendar.date(byAdding: .day, value: -selectedTimeRange.days, to: today) else {
            return 0
        }
        return dataManager.getMealsForDateRange(from: startDate, to: today).count
    }

    private var mostFrequentFoods: [(String, Int)] {
        dataManager.getMostFrequentFoods(limit: 5)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Time range picker
                    Picker("Time Range", selection: $selectedTimeRange) {
                        ForEach(TimeRange.allCases, id: \.self) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)

                    // Summary cards
                    HStack(spacing: 16) {
                        StatCard(
                            title: "Avg. Daily",
                            value: "\(Int(averageCalories))",
                            unit: "kcal",
                            icon: "flame.fill",
                            color: .orange
                        )

                        StatCard(
                            title: "Total Meals",
                            value: "\(totalMeals)",
                            unit: "meals",
                            icon: "fork.knife",
                            color: .blue
                        )
                    }
                    .padding(.horizontal)

                    // Calorie chart
                    if !dailyCalories.isEmpty && dailyCalories.contains(where: { $0.1 > 0 }) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Daily Calories")
                                .font(.title3)
                                .fontWeight(.bold)
                                .padding(.horizontal)

                            CalorieChart(data: dailyCalories, timeRange: selectedTimeRange)
                                .frame(height: 220)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                .padding(.horizontal)
                        }
                    }

                    // Most frequent foods
                    if !mostFrequentFoods.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Most Frequent Foods")
                                .font(.title3)
                                .fontWeight(.bold)
                                .padding(.horizontal)

                            VStack(spacing: 8) {
                                ForEach(mostFrequentFoods, id: \.0) { food, count in
                                    HStack {
                                        Text(food)
                                            .font(.headline)
                                        Spacer()
                                        Text("\(count)x")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 4)
                                            .background(Color.blue.opacity(0.1))
                                            .cornerRadius(8)
                                    }
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Macro breakdown
                    if totalMeals > 0 {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Macronutrient Breakdown")
                                .font(.title3)
                                .fontWeight(.bold)
                                .padding(.horizontal)

                            let calendar = Calendar.current
                            let today = Date()
                            let startDate = calendar.date(byAdding: .day, value: -selectedTimeRange.days, to: today) ?? today
                            let meals = dataManager.getMealsForDateRange(from: startDate, to: today)

                            let totalProtein = meals.reduce(0) { $0 + $1.totalProtein }
                            let totalCarbs = meals.reduce(0) { $0 + $1.totalCarbs }
                            let totalFat = meals.reduce(0) { $0 + $1.totalFat }
                            let total = totalProtein + totalCarbs + totalFat

                            if total > 0 {
                                VStack(spacing: 16) {
                                    MacroBar(
                                        protein: totalProtein / total,
                                        carbs: totalCarbs / total,
                                        fat: totalFat / total
                                    )
                                    .frame(height: 30)

                                    HStack(spacing: 20) {
                                        MacroLegend(
                                            title: "Protein",
                                            amount: totalProtein,
                                            percentage: (totalProtein / total) * 100,
                                            color: .red
                                        )
                                        MacroLegend(
                                            title: "Carbs",
                                            amount: totalCarbs,
                                            percentage: (totalCarbs / total) * 100,
                                            color: .orange
                                        )
                                        MacroLegend(
                                            title: "Fat",
                                            amount: totalFat,
                                            percentage: (totalFat / total) * 100,
                                            color: .purple
                                        )
                                    }
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                .padding(.horizontal)
                            }
                        }
                    }

                    if dataManager.meals.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.secondary)
                            Text("No Analytics Available")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("Start logging meals to see your analytics")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 60)
                    }

                    Spacer(minLength: 40)
                }
                .padding(.vertical)
            }
            .navigationTitle("Analytics")
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .bold))
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Calorie Chart

struct CalorieChart: View {
    let data: [(Date, Double)]
    let timeRange: AnalyticsView.TimeRange

    var body: some View {
        // Simple bar chart representation
        // In iOS 16+, you could use the Charts framework
        GeometryReader { geometry in
            let maxCalories = data.map { $0.1 }.max() ?? 1
            let barWidth = geometry.size.width / CGFloat(data.count) - 4

            HStack(alignment: .bottom, spacing: 4) {
                ForEach(Array(data.enumerated()), id: \.offset) { index, item in
                    VStack(spacing: 4) {
                        Spacer()

                        if item.1 > 0 {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.blue)
                                .frame(
                                    width: barWidth,
                                    height: (item.1 / maxCalories) * (geometry.size.height - 30)
                                )
                        } else {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: barWidth, height: 4)
                        }

                        if shouldShowLabel(index: index) {
                            Text(formatDate(item.0))
                                .font(.system(size: 8))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
    }

    private func shouldShowLabel(index: Int) -> Bool {
        switch timeRange {
        case .week:
            return true
        case .month:
            return index % 5 == 0
        case .threeMonths:
            return index % 15 == 0
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }
}

// MARK: - Macro Bar

struct MacroBar: View {
    let protein: Double
    let carbs: Double
    let fat: Double

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(Color.red)
                    .frame(width: geometry.size.width * protein)

                Rectangle()
                    .fill(Color.orange)
                    .frame(width: geometry.size.width * carbs)

                Rectangle()
                    .fill(Color.purple)
                    .frame(width: geometry.size.width * fat)
            }
        }
        .cornerRadius(8)
    }
}

// MARK: - Macro Legend

struct MacroLegend: View {
    let title: String
    let amount: Double
    let percentage: Double
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text("\(Int(amount))g")
                .font(.headline)
            Text("\(Int(percentage))%")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
