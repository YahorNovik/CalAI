import SwiftUI

struct ContentView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(1)

            AnalyticsView()
                .tabItem {
                    Label("Analytics", systemImage: "chart.bar.fill")
                }
                .tag(2)
        }
    }
}

// MARK: - Home View

struct HomeView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showCamera = false
    @State private var capturedImage: UIImage?
    @State private var isProcessing = false
    @State private var showIngredientReview = false
    @State private var recognizedIngredients: [Ingredient] = []

    var todayCalories: Double {
        dataManager.getTotalCalories(for: Date())
    }

    var todayMeals: [Meal] {
        let calendar = Calendar.current
        return dataManager.meals.filter { calendar.isDate($0.date, inSameDayAs: Date()) }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Today's summary card
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Today's Intake")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Text("\(Int(todayCalories)) kcal")
                                    .font(.system(size: 48, weight: .bold))
                                    .foregroundColor(.blue)
                            }
                            Spacer()
                        }

                        if !todayMeals.isEmpty {
                            Divider()

                            HStack(spacing: 20) {
                                let totalProtein = todayMeals.reduce(0) { $0 + $1.totalProtein }
                                let totalCarbs = todayMeals.reduce(0) { $0 + $1.totalCarbs }
                                let totalFat = todayMeals.reduce(0) { $0 + $1.totalFat }

                                MacroSummary(title: "Protein", value: totalProtein, color: .red)
                                MacroSummary(title: "Carbs", value: totalCarbs, color: .orange)
                                MacroSummary(title: "Fat", value: totalFat, color: .purple)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    .padding(.top)

                    // Add meal button
                    Button(action: {
                        showCamera = true
                    }) {
                        HStack {
                            Image(systemName: "camera.fill")
                                .font(.title2)
                            Text("Add New Meal")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 64)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .padding(.horizontal)

                    // Recent meals
                    if !todayMeals.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Today's Meals")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)

                            ForEach(todayMeals) { meal in
                                MealCard(meal: meal)
                                    .padding(.horizontal)
                            }
                        }
                    } else {
                        VStack(spacing: 16) {
                            Image(systemName: "fork.knife.circle")
                                .font(.system(size: 64))
                                .foregroundColor(.secondary)
                            Text("No meals logged today")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            Text("Start by adding your first meal")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 40)
                    }

                    Spacer(minLength: 40)
                }
            }
            .navigationTitle("CalAI")
            .sheet(isPresented: $showCamera) {
                CameraView(selectedImage: $capturedImage)
            }
            .onChange(of: capturedImage) { image in
                if image != nil {
                    processImage()
                }
            }
            .sheet(isPresented: $showIngredientReview) {
                if let image = capturedImage {
                    IngredientReviewView(
                        ingredients: recognizedIngredients,
                        mealImage: image
                    )
                }
            }
            .overlay {
                if isProcessing {
                    ZStack {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()

                        VStack(spacing: 20) {
                            ProgressView()
                                .scaleEffect(1.5)
                                .tint(.white)
                            Text("Analyzing your meal...")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        .padding(40)
                        .background(Color(.systemGray5))
                        .cornerRadius(20)
                    }
                }
            }
        }
    }

    private func processImage() {
        guard let image = capturedImage else { return }

        isProcessing = true

        Task {
            do {
                let result = try await FoodRecognitionService.shared.recognizeFood(from: image)

                await MainActor.run {
                    recognizedIngredients = result.ingredients
                    isProcessing = false
                    showIngredientReview = true
                }
            } catch {
                await MainActor.run {
                    isProcessing = false
                    // Handle error - could show an alert
                }
            }
        }
    }
}

// MARK: - Macro Summary

struct MacroSummary: View {
    let title: String
    let value: Double
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text("\(Int(value))g")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Meal Card

struct MealCard: View {
    let meal: Meal

    var body: some View {
        HStack(spacing: 16) {
            // Meal image or placeholder
            if let imageData = meal.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipped()
                    .cornerRadius(12)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray5))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Image(systemName: "fork.knife")
                            .foregroundColor(.secondary)
                    )
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(meal.date, style: .time)
                    .font(.headline)

                Text("\(Int(meal.totalCalories)) kcal")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)

                Text("\(meal.ingredients.count) ingredients")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
