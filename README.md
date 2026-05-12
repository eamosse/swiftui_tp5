# Séance 5 — Exercices : guidé puis autonome

À la fin de cette séance, **MyRecipes** sera complet côté CRUD en mémoire : l'utilisateur pourra **créer**, **éditer** et **supprimer** ses recettes via un vrai formulaire iOS validé en temps réel.

```
Séance 4 : Lecture (liste + détail) → Séance 5 : Écriture (formulaire)
```

> Cette séance est **structurée en deux temps** : une partie guidée (50 % du TP) qui vous accompagne pas à pas pour construire le squelette du formulaire, puis une **partie autonome** (50 %) où vous appliquez ce que vous avez appris pour terminer la validation et le workflow d'édition. Pour la partie autonome, vous n'aurez que des **pistes** — à vous d'écrire le code.

---

## Prérequis — Vérifier votre projet

Vérifie que le projet `MyRecipes` qui compile et lance.


---

# 🟢 Exercice 5.1 — EditRecipeView (PARTIE GUIDÉE)

> Objectif : construire le formulaire complet et le présenter en sheet depuis la liste.

## Ce qu'on va construire

```
┌──────────────────────────┐
│ Annuler Nouvelle Enreg.  │ ← toolbar : cancel + confirm
├──────────────────────────┤
│ INFORMATIONS             │
│  Titre   _____________   │
│  Résumé  _____________   │
├──────────────────────────┤
│ QUANTITÉS                │
│  Durée: 30 min    [- +]  │
│  Portions: 4      [- +]  │
│  ⬤ Facile  Moyen Diff.   │
├──────────────────────────┤
│ INGRÉDIENTS              │
│  • 200 g de farine       │
│  ⊕ Ajouter un ingrédient │
└──────────────────────────┘
```

## Étape 1.1 — Préparer le store pour la création

Avant de construire le formulaire, le store doit savoir **ajouter** une recette. Ouvrez `RecipeStore.swift` et vérifiez que vous avez la méthode `add` :

```swift
func add(_ recipe: Recipe) {
    recipes.insert(recipe, at: 0)
}
```

Ajoutez aussi une méthode `update` (utile pour 5.3) :

```swift
func update(_ recipe: Recipe) {
    guard let index = recipes.firstIndex(where: { $0.id == recipe.id }) else { return }
    recipes[index] = recipe
}
```

## Étape 1.2 — Créer le fichier EditRecipeView

1. Clic droit sur le projet → **New File…** → **SwiftUI View**.
2. Nommez-le `EditRecipeView`.
3. Remplacez le contenu par le squelette minimal :

```swift
import SwiftUI

struct EditRecipeView: View {
    /// Le brouillon que l'utilisateur édite. Une COPIE de la recette,
    /// jamais la recette du store directement.
    @State var draft: Recipe

    /// Callback appelé quand l'utilisateur valide. Le parent décide
    /// si c'est un add ou un update.
    var onSave: (Recipe) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Text("Formulaire à venir…")
            }
            .navigationTitle("Nouvelle recette")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        onSave(draft)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}

#Preview {
    EditRecipeView(draft: Recipe(
        title: "", summary: "",
        durationMinutes: 30, servings: 4,
        imageName: "", difficulty: .easy,
        ingredients: [], steps: []
    )) { _ in }
}
```

**À comprendre** :
- `@State var draft: Recipe` — la vue POSSÈDE son brouillon. C'est sa copie modifiable.
- `onSave: (Recipe) -> Void` — pattern classique : on délègue la décision au parent.
- `@Environment(\.dismiss)` — permet de fermer la sheet programmatiquement.
- `.cancellationAction` / `.confirmationAction` — placement sémantique iOS (left/right en gras).

## Étape 1.3 — Section INFORMATIONS

Remplacez `Text("Formulaire à venir…")` par votre première section :

```swift
Section("Informations") {
    TextField("Titre de la recette", text: $draft.title)

    TextField("Résumé", text: $draft.summary, axis: .vertical)
        .lineLimit(2...5)
}
```

**À comprendre** :
- `$draft.title` — le `$` crée un Binding sur la propriété `title` du draft. Le TextField peut LIRE et MODIFIER.
- `axis: .vertical` + `lineLimit(2...5)` — le champ s'agrandit entre 2 et 5 lignes selon le contenu.

## Étape 1.4 — Section QUANTITÉS

Sous la première Section, ajoutez :

```swift
Section("Quantités") {
    Stepper("Durée : \(draft.durationMinutes) min",
            value: $draft.durationMinutes,
            in: 5...300, step: 5)

    Stepper("Portions : \(draft.servings)",
            value: $draft.servings,
            in: 1...20)

    Picker("Difficulté", selection: $draft.difficulty) {
        ForEach(Difficulty.allCases) { difficulty in
            Text(difficulty.rawValue).tag(difficulty)
        }
    }
    .pickerStyle(.segmented)
}
```

**À comprendre** :
- `Stepper(value: in:)` — incrémente / décrémente dans une plage. `step: 5` saute par 5.
- `Picker(selection:)` + `.pickerStyle(.segmented)` — boutons côte à côte (Facile / Moyen / Difficile).
- `Difficulty.allCases` — fourni par la conformance à `CaseIterable`.
- `.tag(difficulty)` — connecte chaque option à la valeur correspondante.

## Étape 1.5 — Section INGRÉDIENTS

Cette section a une particularité : on doit pouvoir **ajouter** et **supprimer** des ingrédients dynamiquement.

```swift
Section {
    ForEach($draft.ingredients) { $ingredient in
        HStack(spacing: 8) {
            TextField("Nom", text: $ingredient.name)

            TextField("Qté", value: $ingredient.quantity,
                      formatter: NumberFormatter())
                .keyboardType(.decimalPad)
                .frame(width: 60)
                .multilineTextAlignment(.trailing)

            TextField("Unité", text: $ingredient.unit)
                .frame(width: 60)
        }
    }
    .onDelete { indexSet in
        draft.ingredients.remove(atOffsets: indexSet)
    }

    Button {
        draft.ingredients.append(
            Ingredient(name: "", quantity: 1, unit: "g")
        )
    } label: {
        Label("Ajouter un ingrédient", systemImage: "plus.circle.fill")
    }
} header: {
    Text("Ingrédients")
}
```

**À comprendre** :
- `ForEach($draft.ingredients)` — le `$` ici permet d'itérer en obtenant un Binding sur chaque élément.
- `$ingredient in` — chaque itération expose un Binding modifiable.
- `.onDelete { ... }` — fournit le swipe-to-delete natif sur la List.
- `NumberFormatter()` — convertit automatiquement Double ↔ String.
- `.keyboardType(.decimalPad)` — clavier numérique avec point décimal.

## Étape 1.6 — Section ÉTAPES

Sous Ingrédients, ajoutez :

```swift
Section("Préparation") {
    ForEach($draft.steps.indices, id: \.self) { index in
        TextField("Étape \(index + 1)",
                  text: $draft.steps[index],
                  axis: .vertical)
            .lineLimit(1...3)
    }
    .onDelete { indexSet in
        draft.steps.remove(atOffsets: indexSet)
    }

    Button {
        draft.steps.append("")
    } label: {
        Label("Ajouter une étape", systemImage: "plus.circle.fill")
    }
}
```

**À comprendre** :
- `$draft.steps.indices, id: \.self` — on itère sur les indices car `String` n'est pas `Identifiable`. L'index sert d'id.
- `$draft.steps[index]` — Binding sur l'élément à l'index donné.

## Étape 1.7 — Présenter la sheet depuis la liste

Ouvrez `RecipeListView.swift`. Ajoutez en haut, à côté de votre `@Bindable var store` :

```swift
@State private var showAddSheet = false
```

Puis ajoutez un bouton `+` dans la toolbar de la `NavigationStack`. Après `.searchable(...)`, juste avant `.navigationDestination(...)` :

```swift
.toolbar {
    ToolbarItem(placement: .topBarTrailing) {
        Button {
            showAddSheet = true
        } label: {
            Image(systemName: "plus.circle.fill")
        }
    }
}
.sheet(isPresented: $showAddSheet) {
    EditRecipeView(draft: Recipe(
        title: "", summary: "",
        durationMinutes: 30, servings: 4,
        imageName: "", difficulty: .easy,
        ingredients: [], steps: []
    )) { newRecipe in
        store.add(newRecipe)
    }
    .presentationDetents([.large])
}
```

**À comprendre** :
- `showAddSheet = true` ouvre la sheet, `dismiss()` dans EditRecipeView la ferme.
- Le closure `{ newRecipe in store.add(newRecipe) }` est appelé quand l'utilisateur valide.
- `.presentationDetents([.large])` force la sheet en plein écran (par défaut iOS pourrait la couper).

## Étape 1.8 — Tester

Lancez (`Cmd + R`). Tap sur le **+** en haut à droite → la sheet glisse depuis le bas. Remplissez les champs, ajoutez 2-3 ingrédients, tapez Enregistrer. La sheet se ferme, la nouvelle recette apparaît en tête de liste.

## ✅ Critères de validation 5.1

- [ ] `EditRecipeView.swift` compile.
- [ ] Le bouton `+` ouvre la sheet depuis la liste.
- [ ] Toutes les sections sont visibles : Informations, Quantités, Ingrédients, Préparation.
- [ ] On peut ajouter et supprimer (swipe) des ingrédients et des étapes.
- [ ] Le Picker de difficulté est en mode segmented.
- [ ] Enregistrer ajoute la recette en tête de liste.
- [ ] Annuler ferme la sheet sans rien sauvegarder.

---

# 🟠 Exercice 5.2 — Validation (PARTIE AUTONOME)

> ⏱ **30 minutes** • Objectif : empêcher l'utilisateur d'enregistrer une recette invalide.

## Spécification

Le bouton **Enregistrer** doit être **désactivé** tant que :

- Le titre fait moins de 3 caractères (après trim des espaces).
- La liste d'ingrédients est vide.
- La durée est inférieure ou égale à 0 (déjà bloqué par le Stepper, mais à vérifier).
- Le nombre de portions est inférieur à 1 (idem).

De plus :

- Sous le champ titre, un texte rouge en `.font(.caption)` doit apparaître si le titre est non vide MAIS trop court.
- Le header de la section Ingrédients doit afficher « (au moins un requis) » en rouge si la liste est vide.

## Pistes

1. Ajouter une computed property `isValid: Bool` dans `EditRecipeView`. Logique :

   ```swift
   var isValid: Bool {
       // À vous : combiner les 4 conditions ci-dessus avec && et ||
   }
   ```

   Indice : `title.trimmingCharacters(in: .whitespacesAndNewlines).count >= 3`.

2. Sur le bouton Enregistrer de la toolbar, ajouter `.disabled(!isValid)`.

3. Sous le `TextField("Titre…")`, insérer **conditionnellement** un `Text` rouge. Indice :
   ```swift
   if /* condition */ {
       Text("Le titre doit faire 3 caractères minimum.")
           .font(.caption)
           .foregroundStyle(.red)
   }
   ```

4. Pour le header de section avec couleur conditionnelle :
   ```swift
   Section {
       // …
   } header: {
       HStack {
           Text("Ingrédients")
           if /* condition */ {
               Text("(au moins un requis)")
                   .foregroundStyle(.red)
                   .textCase(nil)   // empêche la majusculisation auto
           }
       }
   }
   ```

## ✅ Critères de validation 5.2

- [ ] Le bouton Enregistrer est grisé par défaut (titre vide + 0 ingrédients).
- [ ] En tapant un titre d'1 caractère, le message d'erreur rouge apparaît.
- [ ] À 3 caractères, le message disparaît.
- [ ] Tant qu'il n'y a aucun ingrédient, le header est en rouge.
- [ ] Le bouton n'est activé que quand TOUTES les conditions sont remplies.

## Pour aller plus loin (optionnel)

- Haptic feedback (`UIImpactFeedbackGenerator`) si l'utilisateur essaie d'agir sur un Stepper hors plage.
- Couleur du bord du TextField rouge si invalide (`overlay(RoundedRectangle...)`).
- Empêcher d'enregistrer si un ingrédient a un nom vide.

---

# 🟠 Exercice 5.3 — Édition unifiée (PARTIE AUTONOME)

> ⏱ **30 minutes** • Objectif : réutiliser `EditRecipeView` pour ÉDITER une recette existante.

## Spécification

Depuis `RecipeDetailView`, ajouter un bouton **« Éditer »** dans la toolbar (à côté du cœur et du ShareLink). Tap → présenter `EditRecipeView` initialisée avec une **copie** de la recette courante. À l'enregistrement, **remplacer** la recette dans le store via `store.update(...)`.

Le titre de la nav bar dans `EditRecipeView` doit refléter le mode :
- « Nouvelle recette » en création
- « Modifier la recette » en édition

## Comment distinguer create vs edit ?

Une recette existante a un ID **déjà présent dans le store**. Une nouvelle recette a un ID qui n'existe pas encore. Dans `RecipeListView`, vous passez `store.add` quand vous créez. Dans `RecipeDetailView`, vous passerez `store.update` quand vous éditez.

## Pistes

1. Ajouter un property au `EditRecipeView` :

   ```swift
   enum Mode { case create, edit }
   let mode: Mode    // ajouté à l'init
   ```

   Et utiliser `mode` dans le `navigationTitle` :
   ```swift
   .navigationTitle(mode == .create ? "Nouvelle recette" : "Modifier la recette")
   ```

2. Dans `RecipeListView.swift`, l'appel devient :
   ```swift
   EditRecipeView(mode: .create, draft: Recipe(...)) { store.add($0) }
   ```

3. Dans `RecipeDetailView.swift` :
   - Ajouter `@State private var showEditSheet = false`.
   - Ajouter un `ToolbarItem(placement: .topBarTrailing)` avec un Button qui affiche un crayon (`pencil` ou `square.and.pencil`).
   - Présenter la sheet :
     ```swift
     .sheet(isPresented: $showEditSheet) {
         EditRecipeView(mode: .edit, draft: recipe) { updated in
             store.update(updated)
         }
         .presentationDetents([.large])
     }
     ```

4. Tester :
   - Ouvrir une recette → tap sur Éditer → modifier le titre → Enregistrer.
   - Retourner à la liste : le titre est mis à jour.
   - Vérifier que le `id` est PRÉSERVÉ (sinon la recette serait dupliquée).

## ✅ Critères de validation 5.3

- [ ] Bouton « crayon » visible dans la toolbar de la vue détail.
- [ ] Tap sur Éditer ouvre une sheet avec les champs pré-remplis.
- [ ] Le titre de la nav bar dans la sheet dit « Modifier la recette ».
- [ ] La modification d'un champ + Enregistrer met à jour la recette dans le store.
- [ ] La liste reflète le changement immédiatement.
- [ ] Le compteur de recettes ne change pas (pas de duplication).

## Pour aller plus loin (optionnel)

- Bouton **Supprimer** en bas de la vue d'édition (en rouge), avec confirmation par `.alert`.
- Détection de modifications non sauvegardées : si l'utilisateur tape Annuler alors qu'il a modifié quelque chose, demander confirmation.
- Ajouter un champ « Date prévue » avec un `DatePicker` (extension du modèle nécessaire).

---

# FAQ — Problèmes courants

### « Cannot find 'Recipe' in scope » dans EditRecipeView

`Recipe.swift` n'est pas dans la cible. Cliquez dessus → File Inspector → cochez `MyRecipes` sous **Target Membership**.

### « Cannot use mutating member on immutable value 'recipe' »

Si vous essayez de modifier directement `recipe.title = ...`, c'est qu'on a une copie figée. La solution est d'utiliser `@State var draft: Recipe` (qui peut être modifié) et de manipuler `$draft.title` via les TextField.

### Le NumberFormatter ne marche pas

Vérifiez que le `TextField(value:formatter:)` reçoit bien un Binding sur un Double (pas un Int). Si vous voulez un Int, créez un NumberFormatter avec `allowsFloats = false`.

### Le clavier cache le bouton Enregistrer

Ajoutez une toolbar de clavier dans le Form :
```swift
.toolbar {
    ToolbarItemGroup(placement: .keyboard) {
        Spacer()
        Button("Terminé") {
            // Vous devez utiliser FocusState pour fermer le clavier
        }
    }
}
```

### Le PickerStyle segmented coupe le dernier choix

Si vos noms de difficulté sont trop longs, le segmented picker tronque. Solutions :
- Raccourcir les noms (« Facile » / « Moyen » / « Difficile » → « Easy » / « Med » / « Hard »).
- Passer en `.pickerStyle(.menu)` qui affiche un menu déroulant.

### Une recette éditée apparaît en double

C'est que vous appelez `store.add(...)` au lieu de `store.update(...)` en mode edit. Vérifiez votre dispatch dans la closure `onSave`.

### Mes ingrédients disparaissent quand je tape vite

Bug rare lié à l'animation. Ajoutez `.animation(nil, value: draft.ingredients.count)` sur le `Form`.

---

# Pour aller plus loin

À la fin de cette séance, vous savez :

- Construire un formulaire iOS natif avec `Form`, `Section`, `header:`, `footer:`.
- Utiliser tous les composants de saisie : `TextField`, `Stepper`, `Picker`, `Toggle`, `NumberFormatter`.
- Travailler avec un **brouillon** (`@State var draft: Recipe`) pour permettre l'annulation.
- Présenter une sheet avec `.sheet(isPresented:)` + `.presentationDetents`.
- Itérer sur une collection en obtenant des Bindings (`ForEach($draft.ingredients)`).
- Permettre l'ajout / suppression dynamique d'éléments (`.onDelete`).
- Implémenter une validation en temps réel avec une **computed property** + `.disabled()`.
- Réutiliser une même vue pour **créer ET éditer** via un mode + un brouillon.

**Préparation pour la séance 6** : pensez à ce qui se passe quand vous fermez et relancez l'app. Toutes vos modifications disparaissent ! La séance 6 introduit **SwiftData** : @Model, @Query, ModelContainer — la persistance moderne d'iOS.

Bon travail ! 🎉