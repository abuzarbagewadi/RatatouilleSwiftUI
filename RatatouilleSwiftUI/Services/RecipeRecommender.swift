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

        let matches = recipes.compactMap { recipe -> RecipeMatch? in
            var matched: [String] = []
            var missing: [String] = []

            for ingredient in recipe.ingredients {
                let normalizedIngredient = normalize(ingredient)
                let hasIngredient = pantry.contains { item in
                    normalizedIngredient.contains(item) || item.contains(normalizedIngredient)
                }

                if hasIngredient {
                    matched.append(ingredient)
                } else {
                    missing.append(ingredient)
                }
            }

            guard !matched.isEmpty else { return nil }
            return RecipeMatch(recipe: recipe, matchedIngredients: matched, missingIngredients: missing)
        }

        return matches
            .sorted { left, right in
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
}

enum RecommenderError: Error {
    case datasetNotFound
}
