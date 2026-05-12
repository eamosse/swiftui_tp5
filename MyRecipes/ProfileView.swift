//
//  ProfileView.swift
//  MyRecipes — Séance 4, exercice 4.3
//
//  Onglet Profil : un simple placeholder pour préfigurer les paramètres.
//  Sera enrichi en séance 6 (gestion des données) et 8 (préférences).
//

import SwiftUI

struct ProfileView: View {

    @State private var notificationsEnabled: Bool = false
    @State private var automaticTheme: Bool = true

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Nom", value: "Étudiant·e")
                    LabeledContent("Recettes créées", value: "0")
                    LabeledContent("Favoris", value: "—")
                }

                Section("Préférences") {
                    Toggle("Notifications", isOn: $notificationsEnabled)
                    Toggle("Thème automatique", isOn: $automaticTheme)
                }

                Section {
                    Button("Réinitialiser les données", role: .destructive) {
                        // TODO: implémenter en séance 6 (SwiftData)
                    }
                }
            }
            .navigationTitle("Profil")
        }
    }
}

#Preview {
    ProfileView()
}
