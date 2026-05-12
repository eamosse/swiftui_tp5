//
//  FavoritesView.swift
//  MyRecipes — Séance 4, exercice 4.3
//
//  L'onglet Favoris : même store partagé, mais filtré sur isFavorite == true.
//  Chaque tab a sa propre NavigationStack indépendante.
//

import SwiftUI

struct FavoritesView: View {

    @Bindable var store: RecipeStore

    var body: some View {
        NavigationStack {
            Group {
                if store.favorites.isEmpty {
                    ContentUnavailableView(
                        "Aucun favori",
                        systemImage: "heart",
                        description: Text("Glissez vers la droite sur une recette pour l'ajouter ici.")
                    )
                } else {
                    List {
                        ForEach(store.favorites) { recipe in
                            NavigationLink(value: recipe) {
                                RecipeCardView(recipe: recipe)
                            }
                            .buttonStyle(.plain)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 8, leading: 16,
                                                      bottom: 8, trailing: 16))
                            .listRowBackground(Color(.systemGroupedBackground))
                            .swipeActions(edge: .leading) {
                                Button {
                                    store.toggleFavorite(recipe.id)
                                } label: {
                                    Label("Retirer", systemImage: "heart.slash")
                                }
                                .tint(.pink)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Favoris")
            .navigationDestination(for: Recipe.self) { recipe in
                RecipeDetailView(store: store, recipeID: recipe.id)
            }
        }
    }
}

// MARK: - Previews

#Preview("Avec favoris") {
    // Préparer un store avec quelques favoris
    let store = RecipeStore()
    store.recipes[0].isFavorite = true
    store.recipes[2].isFavorite = true
    return FavoritesView(store: store)
}

#Preview("Vide") {
    FavoritesView(store: RecipeStore())
}
