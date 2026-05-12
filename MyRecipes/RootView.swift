//
//  RootView.swift
//  MyRecipes — Séance 4, exercice 4.3
//
//  Racine de l'application : TabView à 3 onglets.
//  Détient le STORE PARTAGÉ qui est passé à chaque onglet.
//

import SwiftUI

struct RootView: View {

    /// Single source of truth : un seul store pour toute l'application.
    @State private var store = RecipeStore()

    var body: some View {
        TabView {
            // 1. Onglet Recettes
            RecipeListView(store: store)
                .tabItem {
                    Label("Recettes", systemImage: "book")
                }

            // 2. Onglet Favoris (avec badge dynamique)
            FavoritesView(store: store)
                .tabItem {
                    Label("Favoris", systemImage: "heart")
                }
                .badge(store.favorites.count)

            // 3. Onglet Profil (placeholder)
            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.crop.circle")
                }
        }
        .tint(.orange)
    }
}

#Preview {
    RootView()
}
