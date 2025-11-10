import Foundation

struct RecognitionResult {
    var ingredients: [Ingredient]
    var confidence: Double
    var processingTime: TimeInterval?
}
