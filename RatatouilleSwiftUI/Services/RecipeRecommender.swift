import Foundation

enum RecipeRecommender {
    static func loadRecipes() throws -> [Recipe] {
        guard let url = Bundle.main.url(forResource: "indian_food", withExtension: "csv") else {
            throw RecommenderError.datasetNotFound
        }

        let contents = try String(contentsOf: url, encoding: .utf8)
        let rows = CSVParser.parse(contents)

        return rows.dropFirst().compactMap { row in
            guard row.count >= 9 else { return nil }

            return Recipe(
                name: row[0],
                ingredients: row[1]
                    .split(separator: ",")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty },
                diet: row[2],
                prepTime: Int(row[3]) ?? 0,
                cookTime: Int(row[4]) ?? 0,
                flavorProfile: row[5],
                course: row[6],
                state: row[7],
                region: row[8]
            )
        }
    }

    static func recommend(from pantryItems: [String], limit: Int = 12) throws -> [RecipeMatch] {
        let recipes = try loadRecipes()
        let pantry = Set(pantryItems.map(normalize).filter { !$0.isEmpty })
        let ingredientFrequencies = frequencyTable(for: recipes)

        let matches = recipes.compactMap { recipe -> RecipeMatch? in
            var matched: [String] = []
            var missing: [String] = []
            var matchedCore: [String] = []
            var missingCore: [String] = []
            var matchedWeight = 0.0
            var totalWeight = 0.0
            var matchedCoreWeight = 0.0
            var totalCoreWeight = 0.0

            for ingredient in recipe.ingredients {
                let normalizedIngredient = normalize(ingredient)
                let hasIngredient = pantry.contains { item in
                    normalizedIngredient.contains(item) || item.contains(normalizedIngredient)
                }
                let role = role(for: normalizedIngredient)
                let weight = weight(for: role, ingredient: normalizedIngredient, frequencies: ingredientFrequencies, recipeCount: recipes.count)

                totalWeight += weight
                if role == .core {
                    totalCoreWeight += weight
                }

                if hasIngredient {
                    matched.append(ingredient)
                    matchedWeight += weight

                    if role == .core {
                        matchedCore.append(ingredient)
                        matchedCoreWeight += weight
                    }
                } else {
                    missing.append(ingredient)

                    if role == .core {
                        missingCore.append(ingredient)
                    }
                }
            }

            guard !matched.isEmpty else { return nil }
            let weightedCoverage = totalWeight == 0 ? 0 : matchedWeight / totalWeight
            let coreCoverage = totalCoreWeight == 0 ? weightedCoverage : matchedCoreWeight / totalCoreWeight
            let timeBonus = timeBonus(for: recipe.totalTime)
            let weightedScore = min(1, weightedCoverage * 0.70 + coreCoverage * 0.25 + timeBonus)

            return RecipeMatch(
                recipe: recipe,
                matchedIngredients: matched,
                missingIngredients: missing,
                matchedCoreIngredients: matchedCore,
                missingCoreIngredients: missingCore,
                weightedScore: weightedScore
            )
        }

        return matches
            .sorted { left, right in
                if left.weightedScore != right.weightedScore {
                    return left.weightedScore > right.weightedScore
                }

                if left.missingCoreIngredients.count != right.missingCoreIngredients.count {
                    return left.missingCoreIngredients.count < right.missingCoreIngredients.count
                }

                if left.score != right.score {
                    return left.score > right.score
                }

                if left.missingIngredients.count != right.missingIngredients.count {
                    return left.missingIngredients.count < right.missingIngredients.count
                }

                return left.recipe.totalTime < right.recipe.totalTime
            }
            .prefix(limit)
            .map { $0 }
    }

    private static func normalize(_ value: String) -> String {
        value
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func frequencyTable(for recipes: [Recipe]) -> [String: Int] {
        recipes.reduce(into: [:]) { frequencies, recipe in
            let uniqueIngredients = Set(recipe.ingredients.map(normalize).filter { !$0.isEmpty })

            for ingredient in uniqueIngredients {
                frequencies[ingredient, default: 0] += 1
            }
        }
    }

    private static func role(for ingredient: String) -> IngredientRole {
        if pantryIngredients.contains(ingredient) {
            return .pantry
        }

        if flavorIngredients.contains(ingredient) {
            return .flavor
        }

        if optionalIngredients.contains(ingredient) {
            return .optional
        }

        if coreIngredients.contains(ingredient) {
            return .core
        }

        return .core
    }

    private static func weight(
        for role: IngredientRole,
        ingredient: String,
        frequencies: [String: Int],
        recipeCount: Int
    ) -> Double {
        let frequency = Double(frequencies[ingredient, default: 1])
        let totalRecipes = Double(max(recipeCount, 1))
        let rarity = 1 - min(frequency / totalRecipes, 1)

        switch role {
        case .core:
            return 2.4 + rarity * 1.4
        case .flavor:
            return 1.2 + rarity * 0.8
        case .optional:
            return 0.7 + rarity * 0.3
        case .pantry:
            return 0.25
        }
    }

    private static func timeBonus(for totalTime: Int) -> Double {
        switch totalTime {
        case 1...30:
            return 0.05
        case 31...60:
            return 0.03
        default:
            return 0
        }
    }
}

enum RecommenderError: Error {
    case datasetNotFound
}

private enum IngredientRole {
    case core
    case flavor
    case pantry
    case optional
}

private let coreIngredients: Set<String> = [
    "almonds",
    "banana",
    "basmati rice",
    "beans",
    "beef",
    "besan",
    "bread",
    "brinjal",
    "carrots",
    "cashews",
    "chana dal",
    "chicken",
    "chickpea flour",
    "coconut",
    "corn",
    "curd",
    "dal",
    "egg",
    "fish",
    "flour",
    "gram flour",
    "jaggery",
    "lentil flour",
    "maida",
    "maida flour",
    "milk",
    "milk powder",
    "mushroom",
    "mutton",
    "paneer",
    "pistachio",
    "plain flour",
    "poha",
    "potato",
    "rice",
    "semolina",
    "urad dal",
    "wheat flour",
    "yogurt"
]

private let flavorIngredients: Set<String> = [
    "amchur powder",
    "bay leaf",
    "black pepper",
    "cardamom",
    "chilli",
    "cinnamon",
    "cloves",
    "coriander powder",
    "cumin",
    "curry leaves",
    "fennel",
    "garam masala",
    "garlic",
    "ginger",
    "green cardamom",
    "green chili",
    "kasuri methi",
    "kewra",
    "mustard seeds",
    "red chili",
    "rose water",
    "saffron",
    "tamarind",
    "turmeric",
    "vinegar"
]

private let pantryIngredients: Set<String> = [
    "baking powder",
    "baking soda",
    "butter",
    "clarified butter",
    "corn flour",
    "ghee",
    "oil",
    "salt",
    "sugar",
    "sugar syrup",
    "water"
]

private let optionalIngredients: Set<String> = [
    "coriander",
    "lemon",
    "mint",
    "raisins"
]
