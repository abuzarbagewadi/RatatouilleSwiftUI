import SwiftUI

struct PantryView: View {
    @EnvironmentObject private var pantryStore: PantryStore
    @State private var ingredient = ""

    var body: some View {
        VStack(spacing: 0) {
            header

            VStack(spacing: 18) {
                HStack(spacing: 10) {
                    TextField("Ingredient", text: $ingredient)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .onSubmit(addIngredient)
                        .padding(14)
                        .background(AppTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Button(action: addIngredient) {
                        Image(systemName: "plus")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(AppTheme.coral)
                            .clipShape(Circle())
                    }
                    .accessibilityLabel("Add ingredient")
                }

                if pantryStore.ingredients.isEmpty {
                    ContentUnavailableView(
                        "Pantry is empty",
                        systemImage: "basket",
                        description: Text("Add milk, rice, flour, sugar, paneer, potato, onion, or anything in your kitchen.")
                    )
                    .frame(maxHeight: .infinity)
                } else {
                    ingredientList
                }

                NavigationLink {
                    ResultsView()
                } label: {
                    Label("Find Recipes", systemImage: "sparkles")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(pantryStore.ingredients.isEmpty ? Color.gray : AppTheme.ink)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .disabled(pantryStore.ingredients.isEmpty)
            }
            .padding(20)
            .background(.white)
        }
        .background(AppTheme.background)
        .navigationTitle("Pantry")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    IngredientScannerView()
                } label: {
                    Image(systemName: "camera.viewfinder")
                }
                .accessibilityLabel("Open ingredient scanner")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What is in your kitchen?")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            Text("\(pantryStore.ingredients.count) ingredients added / recommendations run on-device")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(AppTheme.mint)
    }

    private var ingredientList: some View {
        List {
            ForEach(pantryStore.ingredients, id: \.self) { ingredient in
                HStack {
                    Label(ingredient, systemImage: "leaf.fill")
                        .foregroundStyle(AppTheme.ink)
                    Spacer()
                    Button {
                        pantryStore.remove(ingredient)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AppTheme.coral)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remove \(ingredient)")
                }
                .padding(.vertical, 6)
            }
        }
        .listStyle(.plain)
    }

    private func addIngredient() {
        pantryStore.add(ingredient)
        ingredient = ""
    }
}
