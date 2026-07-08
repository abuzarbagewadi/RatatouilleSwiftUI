import Foundation

struct Recipe: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let ingredients: [String]
    let diet: String
    let prepTime: Int
    let cookTime: Int
    let flavorProfile: String
    let course: String
    let state: String
    let region: String

    var totalTime: Int {
        prepTime + cookTime
    }
}

struct RecipeMatch: Identifiable, Hashable {
    let id = UUID()
    let recipe: Recipe
    let matchedIngredients: [String]
    let missingIngredients: [String]
    let matchedCoreIngredients: [String]
    let missingCoreIngredients: [String]
    let weightedScore: Double

    var score: Int {
        matchedIngredients.count
    }

    var matchRatio: Double {
        weightedScore
    }
}
