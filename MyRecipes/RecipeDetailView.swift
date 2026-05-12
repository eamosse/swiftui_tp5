//
//  RecipeDetailView.swift
//  MyRecipes — Séance 4, exercices 4.1 et 4.2
//
//  Vue détail riche : image héro, métadonnées, ingrédients, étapes numérotées.
//  Bouton favori + ShareLink dans la toolbar de navigation.
//

import SwiftUI

struct RecipeDetailView: View {

    /// On lie le store, pas une copie de recette : la vue détail reste à jour
    /// quand le favori change (ou si la recette est modifiée en séance 5).
    @Bindable var store: RecipeStore

    /// On garde l'ID et on retrouve la recette à chaque accès via le store.
    let recipeID: UUID

    private var recipe: Recipe {
        store.recipes.first(where: { $0.id == recipeID }) ?? .placeholder
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // MARK: - Image héro
                ZStack {
                    LinearGradient(
                        colors: [.orange, .pink.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.white.opacity(0.85))
                }
                .frame(height: 250)
                .clipped()

                // MARK: - Titre + résumé + métadonnées
                VStack(alignment: .leading, spacing: 8) {
                    Text(recipe.title)
                        .font(.largeTitle.bold())

                    Text(recipe.summary)
                        .font(.body)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 16) {
                        Label("\(recipe.durationMinutes) min", systemImage: "clock")
                        Label("\(recipe.servings) pers.", systemImage: "person.2")
                        Label(recipe.difficulty.rawValue,
                              systemImage: recipe.difficulty.iconName)
                            .foregroundStyle(.orange)
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
                }
                .padding()

                Divider()

                // MARK: - Ingrédients
                VStack(alignment: .leading, spacing: 12) {
                    Text("INGRÉDIENTS")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                        .tracking(1.5)

                    ForEach(recipe.ingredients) { ingredient in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundStyle(.orange)
                            Text(ingredient.displayText)
                        }
                    }
                }
                .padding()

                Divider()

                // MARK: - Préparation
                VStack(alignment: .leading, spacing: 16) {
                    Text("PRÉPARATION")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                        .tracking(1.5)

                    ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text("\(index + 1)")
                                .font(.headline)
                                .foregroundStyle(.orange)
                                .frame(width: 28, height: 28)
                                .background(Color.orange.opacity(0.15), in: Circle())

                            Text(step)
                                .font(.body)
                        }
                    }
                }
                .padding()
                .padding(.bottom, 24)
            }
        }
        .navigationTitle(recipe.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // MARK: - Bouton favori
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.toggleFavorite(recipe.id)
                } label: {
                    Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                }
                .tint(.pink)
            }
            // MARK: - Bouton partage
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: "Découvrez \(recipe.title) sur MyRecipes !")
            }
        }
    }
}

// MARK: - Preview

#Preview("Détail") {
    NavigationStack {
        RecipeDetailView(store: RecipeStore(),
                         recipeID: MockData.sample[0].id)
    }
}

#Preview("Détail (mode sombre)") {
    NavigationStack {
        RecipeDetailView(store: RecipeStore(),
                         recipeID: MockData.sample[2].id)
    }
    .preferredColorScheme(.dark)
}
