import Combine
import Foundation

final class PantryStore: ObservableObject {
    @Published var ingredients: [String] = []

    init(ingredients: [String] = []) {
        self.ingredients = ingredients
    }

    func add(_ value: String) {
        let cleaned = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }

        let exists = ingredients.contains { existing in
            existing.compare(cleaned, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }

        if !exists {
            ingredients.append(cleaned)
        }
    }

    func remove(_ value: String) {
        ingredients.removeAll { $0 == value }
    }

    func clear() {
        ingredients.removeAll()
    }
}
