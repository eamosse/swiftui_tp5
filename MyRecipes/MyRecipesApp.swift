//
//  MyRecipesApp.swift
//  MyRecipes — Séance 4
//
//  Point d'entrée mis à jour : lance désormais RootView (TabView)
//  au lieu de ContentView.
//

import SwiftUI

@main
struct MyRecipesApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
