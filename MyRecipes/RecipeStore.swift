//
//  RecipeStore.swift
//  MyRecipes — Séance 3, inchangé.
//
//  Le store observable, source de vérité unique partagée entre TOUS les onglets.
//

import Foundation
import Observation

@Observable
final class RecipeStore {

    var recipes: [Recipe]
    var query: String = ""

    init(recipes: [Recipe] = MockData.sample) {
        self.recipes = recipes
    }

    // MARK: - Lecture filtrée

    var filtered: [Recipe] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return recipes }
        return recipes.filter { recipe in
            recipe.title.localizedCaseInsensitiveContains(trimmed)
            ||
            recipe.ingredients.contains { ingredient in
                ingredient.name.localizedCaseInsensitiveContains(trimmed)
            }
        }
    }

    /// Computed property — recalculée à chaque accès. Indispensable pour
    /// que TabView.badge se mette à jour quand isFavorite change.
    var favorites: [Recipe] {
        recipes.filter(\.isFavorite)
    }

    // MARK: - Mutations

    func toggleFavorite(_ id: UUID) {
        guard let index = recipes.firstIndex(where: { $0.id == id }) else { return }
        recipes[index].isFavorite.toggle()
    }

    func delete(_ id: UUID) {
        recipes.removeAll { $0.id == id }
    }

    func add(_ recipe: Recipe) {
        recipes.insert(recipe, at: 0)
    }
}
