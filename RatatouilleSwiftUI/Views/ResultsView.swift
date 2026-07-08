import SwiftUI

struct ResultsView: View {
    @EnvironmentObject private var pantryStore: PantryStore
    @State private var matches: [RecipeMatch] = []
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let errorMessage {
                    ContentUnavailableView("Recipes unavailable", systemImage: "exclamationmark.triangle", description: Text(errorMessage))
                } else if matches.isEmpty {
                    ContentUnavailableView(
                        "No strong matches",
                        systemImage: "magnifyingglass",
                        description: Text("Try adding common ingredients like milk, flour, rice, potato, sugar, onion, or paneer.")
                    )
                } else {
                    topMatch(matches[0])

                    HStack {
                        Text("More Options")
                            .font(.title3.bold())
                        Spacer()
                        Text("\(matches.count) found")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                        .padding(.top, 8)

                    ForEach(matches.dropFirst()) { match in
                        NavigationLink {
                            RecipeDetailView(match: match)
                        } label: {
                            RecipeRow(match: match)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(20)
        }
        .background(AppTheme.background)
        .navigationTitle("Matches")
        .task {
            refreshMatches()
        }
    }

    private func topMatch(_ match: RecipeMatch) -> some View {
        NavigationLink {
            RecipeDetailView(match: match)
        } label: {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Best Match")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.coral)

                        Text(match.recipe.name)
                            .font(.largeTitle.bold())
                            .foregroundStyle(AppTheme.ink)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)

                        Text("\(Int(match.matchRatio * 100))% pantry fit / \(match.recipe.totalTime) min")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "sparkles")
                        .font(.title.bold())
                        .foregroundStyle(AppTheme.saffron)
                }

                MatchSummary(match: match)
            }
            .padding(18)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 18, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }

    private func refreshMatches() {
        do {
            matches = try RecipeRecommender.recommend(from: pantryStore.ingredients)
        } catch {
            errorMessage = "The local recipe dataset could not be loaded."
        }
    }

}

struct RecipeRow: View {
    let match: RecipeMatch

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(match.recipe.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)

                Text("\(match.score) matched / \(match.missingIngredients.count) missing / \(match.recipe.totalTime) min")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(Int(match.matchRatio * 100))%")
                .font(.caption.bold())
                .foregroundStyle(.white)
                .padding(8)
                .background(AppTheme.mint)
                .clipShape(Capsule())
        }
        .padding(16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct MatchSummary: View {
    let match: RecipeMatch

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(match.matchedIngredients.joined(separator: ", "), systemImage: "checkmark.circle.fill")
                .foregroundStyle(AppTheme.mint)

            if !match.matchedCoreIngredients.isEmpty {
                Label("Core: \(match.matchedCoreIngredients.prefix(3).joined(separator: ", "))", systemImage: "star.fill")
                    .foregroundStyle(AppTheme.saffron)
            }

            if !match.missingIngredients.isEmpty {
                Label(match.missingIngredients.prefix(4).joined(separator: ", "), systemImage: "cart")
                    .foregroundStyle(AppTheme.coral)
            }
        }
        .font(.subheadline)
        .lineLimit(2)
    }
}
