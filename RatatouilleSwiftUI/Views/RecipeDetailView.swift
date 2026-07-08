import SwiftUI

struct RecipeDetailView: View {
    let match: RecipeMatch

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text(match.recipe.name)
                        .font(.largeTitle.bold())
                        .foregroundStyle(AppTheme.ink)

                    HStack {
                        Label("\(Int(match.matchRatio * 100))% fit", systemImage: "sparkles")
                        Label("\(match.recipe.totalTime) min", systemImage: "clock")
                        Label(match.recipe.course.capitalized, systemImage: "menucard")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }

            Section("You Have") {
                if !match.matchedCoreIngredients.isEmpty {
                    ForEach(match.matchedCoreIngredients, id: \.self) { ingredient in
                        Label(ingredient, systemImage: "star.fill")
                            .foregroundStyle(AppTheme.saffron)
                    }
                }

                ForEach(match.matchedIngredients, id: \.self) { ingredient in
                    if !match.matchedCoreIngredients.contains(ingredient) {
                        Label(ingredient, systemImage: "checkmark.circle.fill")
                            .foregroundStyle(AppTheme.mint)
                    }
                }
            }

            Section("You May Need") {
                if !match.missingCoreIngredients.isEmpty {
                    ForEach(match.missingCoreIngredients, id: \.self) { ingredient in
                        Label(ingredient, systemImage: "star")
                            .foregroundStyle(AppTheme.coral)
                    }
                }

                ForEach(match.missingIngredients, id: \.self) { ingredient in
                    if !match.missingCoreIngredients.contains(ingredient) {
                        Label(ingredient, systemImage: "cart")
                            .foregroundStyle(AppTheme.coral)
                    }
                }
            }

            Section("Recipe Info") {
                LabeledContent("Diet", value: match.recipe.diet.capitalized)
                LabeledContent("Flavor", value: match.recipe.flavorProfile.capitalized)
                LabeledContent("Region", value: match.recipe.region)
                LabeledContent("State", value: match.recipe.state)
                LabeledContent("Prep", value: "\(match.recipe.prepTime) min")
                LabeledContent("Cook", value: "\(match.recipe.cookTime) min")
            }
        }
        .navigationTitle("Recipe")
    }
}
