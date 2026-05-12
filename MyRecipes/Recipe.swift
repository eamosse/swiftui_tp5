//
//  Recipe.swift
//  MyRecipes — Séance 1, ajout placeholder en séance 4
//
//  Modèle de données : Recipe, Ingredient, Difficulty + placeholder.
//

import Foundation

// MARK: - Difficulty

enum Difficulty: String, CaseIterable, Identifiable, Codable {
    case easy   = "Facile"
    case medium = "Moyen"
    case hard   = "Difficile"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .easy:   return "leaf"
        case .medium: return "flame"
        case .hard:   return "bolt"
        }
    }
}

// MARK: - Ingredient

struct Ingredient: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var name: String
    var quantity: Double
    var unit: String

    var displayText: String {
        let formattedQty = quantity.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(quantity))
            : String(format: "%.1f", quantity)
        if unit.isEmpty {
            return "\(formattedQty) \(name)"
        }
        return "\(formattedQty) \(unit) de \(name)"
    }
}

// MARK: - Recipe

struct Recipe: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var title: String
    var summary: String
    var durationMinutes: Int
    var servings: Int
    var imageName: String
    var difficulty: Difficulty
    var ingredients: [Ingredient]
    var steps: [String]
    var isFavorite: Bool = false

    var quickInfo: String {
        "\(durationMinutes) min · \(servings) pers."
    }
}

// MARK: - Placeholder

extension Recipe {
    /// Recette vide servant de garde-fou quand l'ID demandé n'existe plus
    /// dans le store (ex. après suppression).
    static let placeholder = Recipe(
        title: "Recette",
        summary: "",
        durationMinutes: 0,
        servings: 0,
        imageName: "",
        difficulty: .easy,
        ingredients: [],
        steps: []
    )
}
