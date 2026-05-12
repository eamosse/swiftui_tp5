//
//  RecipeListView.swift
//  MyRecipes — Séance 4
//
//  Liste de recettes avec recherche, swipe favori/suppression,
//  et navigation vers RecipeDetailView via NavigationLink(value:).
//

import SwiftUI

struct RecipeListView: View {

    @Bindable var store: RecipeStore

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.filtered) { recipe in
                    // ① NavigationLink typé : déclenche navigationDestination(for: Recipe.self)
                    NavigationLink(value: recipe) {
                        RecipeCardView(recipe: recipe)
                    }
                    .buttonStyle(.plain)   // retire la flèche bleue native
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color(.systemGroupedBackground))
                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                        Button {
                            store.toggleFavorite(recipe.id)
                        } label: {
                            Label(recipe.isFavorite ? "Retirer" : "Favori",
                                  systemImage: recipe.isFavorite
                                               ? "heart.slash" : "heart")
                        }
                        .tint(.pink)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            store.delete(recipe.id)
                        } label: {
                            Label("Supprimer", systemImage: "trash")
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if recipe.isFavorite {
                            Image(systemName: "heart.fill")
                                .foregroundStyle(.pink)
                                .padding(8)
                                .background(.thinMaterial, in: Circle())
                                .padding(12)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Recettes")
            .searchable(
                text: $store.query,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Rechercher une recette ou un ingrédient"
            )
            .overlay {
                if store.filtered.isEmpty && !store.query.isEmpty {
                    ContentUnavailableView.search(text: store.query)
                }
            }
            // ② Destination commune : on connecte le type Recipe à la vue détail
            .navigationDestination(for: Recipe.self) { recipe in
                RecipeDetailView(store: store, recipeID: recipe.id)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    RecipeListView(store: RecipeStore())
}
