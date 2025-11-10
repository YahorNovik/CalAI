# CalAI - AI-Powered Calorie Calculator

CalAI is an intelligent iPhone app that calculates food calories based on photos. Take a picture of your meal, and CalAI will recognize ingredients, estimate weights, and calculate nutritional information automatically.

## Features

### Core Features
- **📸 Photo-Based Recognition**: Take a photo of your meal and let AI identify ingredients
- **⚖️ Weight Estimation**: Automatic weight estimation for recognized ingredients
- **✏️ Manual Editing**: Add, edit, or remove ingredients as needed
- **📊 Calorie Calculation**: Accurate calorie and macronutrient calculations
- **💾 Meal History**: Save and track all your meals over time
- **📈 Analytics Dashboard**: View trends, averages, and insights about your eating habits

### Analytics Features
- Daily, weekly, and monthly calorie tracking
- Average daily calorie intake
- Macronutrient breakdown (protein, carbs, fat)
- Most frequently consumed foods
- Visual charts and graphs

## Tech Stack

- **Language**: Swift
- **UI Framework**: SwiftUI
- **Architecture**: MVVM
- **Data Persistence**: UserDefaults (upgradable to Core Data)
- **Image Recognition**: Configurable (supports GPT-4 Vision, Google Cloud Vision, Clarifai)
- **Nutrition Data**: Mock database (ready for API integration)

## Project Structure

```
CalAI/
├── CalAI/
│   ├── CalAIApp.swift              # App entry point
│   ├── Models/
│   │   ├── FoodItem.swift          # Food item data model
│   │   ├── Ingredient.swift        # Ingredient with weight
│   │   ├── Meal.swift              # Complete meal model
│   │   └── RecognitionResult.swift # AI recognition result
│   ├── Services/
│   │   ├── DataManager.swift       # Data persistence & analytics
│   │   ├── FoodRecognitionService.swift  # AI recognition service
│   │   └── NutritionService.swift  # Nutrition database
│   ├── Views/
│   │   ├── ContentView.swift       # Main tab view
│   │   ├── HomeView.swift          # Home screen
│   │   ├── CameraView.swift        # Camera capture
│   │   ├── IngredientReviewView.swift  # Review & edit ingredients
│   │   ├── AddIngredientView.swift # Add manual ingredients
│   │   ├── EditIngredientView.swift # Edit ingredient weights
│   │   ├── HistoryView.swift       # Meal history
│   │   └── AnalyticsView.swift     # Analytics dashboard
│   ├── Assets.xcassets/
│   └── Info.plist
└── CalAI.xcodeproj/
```

## Setup Instructions

### Prerequisites
- Xcode 14.0 or later
- iOS 15.0 or later
- macOS Ventura or later
- An iPhone or iOS Simulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd CalAI
   ```

2. **Open the project in Xcode**
   ```bash
   open CalAI/CalAI.xcodeproj
   ```

3. **Configure API Keys (Optional)**

   For production use, you'll want to integrate with a real food recognition API. Edit the configuration files:

   - **FoodRecognitionService.swift** (line ~70): Add your API keys
   ```swift
   struct FoodRecognitionConfig {
       static let openAIKey = "your-openai-api-key"
       static let googleCloudKey = "your-google-cloud-key"
       static let clarifaiKey = "your-clarifai-key"
   }
   ```

   - **NutritionService.swift** (line ~100): Add nutrition API keys
   ```swift
   struct NutritionAPIConfig {
       static let usdaAPIKey = "your-usda-api-key"
       static let nutritionixAppID = "your-nutritionix-app-id"
       static let nutritionixAppKey = "your-nutritionix-app-key"
   }
   ```

4. **Build and Run**
   - Select your target device or simulator
   - Press `Cmd + R` or click the Run button
   - Grant camera permissions when prompted

## Usage Guide

### Taking a Meal Photo

1. Tap the "Add New Meal" button on the home screen
2. Choose to take a new photo or select from library
3. Take/select a clear photo of your meal
4. Wait for AI to analyze the image (2-3 seconds)

### Reviewing Ingredients

1. After recognition, you'll see a list of detected ingredients
2. Each ingredient shows:
   - Name
   - Weight (in grams)
   - Calories
   - Macros (protein, carbs, fat)

### Editing Ingredients

- **Edit Weight**: Tap the pencil icon next to any ingredient
- **Delete**: Tap the trash icon to remove an ingredient
- **Add New**: Tap "Add Ingredient" to manually add items

### Saving a Meal

1. Review all ingredients and weights
2. Check the total calorie count at the top
3. Tap "Save Meal" to add to your history

### Viewing History

1. Navigate to the History tab
2. Browse meals by date
3. Tap any meal to view full details
4. Swipe left to delete meals

### Analyzing Your Data

1. Go to the Analytics tab
2. Select time range (Week/Month/3 Months)
3. View:
   - Average daily calories
   - Total meals logged
   - Daily calorie chart
   - Most frequent foods
   - Macronutrient breakdown

## API Integration Guide

### Integrating GPT-4 Vision

The app is structured to easily integrate with OpenAI's GPT-4 Vision API. Here's how:

1. Add your OpenAI API key in `FoodRecognitionService.swift`
2. Implement the `recognizeWithGPT4Vision` method:

```swift
private func recognizeWithGPT4Vision(image: UIImage) async throws -> RecognitionResult {
    guard let imageData = image.jpegData(compressionQuality: 0.8) else {
        throw NSError(domain: "ImageError", code: -1)
    }

    let base64Image = imageData.base64EncodedString()

    // Create API request with prompt
    let prompt = """
    Analyze this food image and return a JSON array of ingredients with:
    - name: food item name
    - weight: estimated weight in grams
    - confidence: confidence score (0-1)

    Format: [{"name": "...", "weight": ..., "confidence": ...}]
    """

    // Make API call, parse response, create Ingredient objects
    // Return RecognitionResult
}
```

### Integrating USDA FoodData Central

For accurate nutrition data:

1. Get a free API key from https://fdc.nal.usda.gov/api-key-signup.html
2. Add it to `NutritionService.swift`
3. Implement the search and details methods to call the USDA API

## Customization

### Adding More Food Items

Edit `NutritionService.swift` and add items to the `createMockDatabase()` method:

```swift
FoodItem(
    name: "Your Food Name",
    calories: 100,  // per 100g
    protein: 10,    // per 100g
    carbs: 20,      // per 100g
    fat: 5,         // per 100g
    fiber: 3        // per 100g (optional)
)
```

### Changing Color Scheme

The app uses semantic colors that adapt to light/dark mode. To customize:
- Edit color values in each View file
- Or add an `Assets.xcassets` color set

### Modifying Recognition Logic

The food recognition service is modular. You can:
- Switch between different AI providers
- Implement custom ML models
- Add confidence thresholds
- Customize ingredient parsing

## Known Limitations

1. **Mock Recognition**: Currently uses mock data for development. Requires API integration for production.
2. **Weight Estimation**: Weight estimation needs real AI integration for accuracy.
3. **Nutrition Database**: Limited mock database. Should be replaced with comprehensive API.
4. **Storage**: Uses UserDefaults. For production with many meals, migrate to Core Data or SQLite.

## Future Enhancements

- [ ] Barcode scanning for packaged foods
- [ ] Recipe creation and storage
- [ ] Daily calorie goals and tracking
- [ ] Export data to CSV/PDF
- [ ] Integration with Apple Health
- [ ] Social features (share meals)
- [ ] Meal recommendations based on goals
- [ ] Voice input for adding foods
- [ ] Apple Watch companion app
- [ ] Widgets for quick logging

## API Recommendations

### Food Recognition APIs
- **GPT-4 Vision** (OpenAI): Best accuracy, higher cost
- **Google Cloud Vision**: Good for general object detection
- **Clarifai Food Model**: Specialized for food recognition
- **LogMeal API**: Specifically designed for food & nutrition
- **Custom CoreML Model**: For offline recognition

### Nutrition Databases
- **USDA FoodData Central**: Free, comprehensive US foods
- **Nutritionix API**: Large database, good search
- **Edamam Food Database**: Recipe and nutrition data
- **MyFitnessPal API**: Extensive user-contributed data

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is available for educational and personal use.

## Support

For issues, questions, or suggestions, please open an issue in the repository.

## Credits

Built with SwiftUI and powered by AI technology.

---

**Note**: This app is for educational purposes. For production use, ensure you comply with all API terms of service and data privacy regulations.
