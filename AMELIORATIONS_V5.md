# 🎉 Améliorations Version 5.0

> **Date** : Octobre 2024  
> **Plugin** : Redmine Project Meta  
> **Redmine** : 6.0+

---

## 📋 Résumé des Améliorations

Cette version apporte **3 améliorations majeures** demandées par l'utilisateur :

1. ✅ **Tâches des sous-projets** : Affichage et sélection des tâches des sous-projets avec groupement intuitif
2. ✅ **Indentation améliorée** : Meilleure visualisation de la hiérarchie des projets
3. ✅ **Champs manuels** : Possibilité de créer des champs non calculés avec saisie manuelle

---

## 1️⃣ Tâches des Sous-Projets

### 🎯 Problème Initial
- Seules les tâches du projet courant étaient affichées
- Pas de visibilité sur les tâches des sous-projets
- Impossibilité de référencer des tâches des projets enfants dans les formules

### ✅ Solution Implémentée

#### Dans le Contrôleur (`project_meta_builder_controller.rb`)
```ruby
def tasks
  # Inclure les tâches du projet et de tous ses sous-projets
  project_ids = @project.self_and_descendants.pluck(:id)
  @issues = Issue.where(project_id: project_ids)
                  .includes(:project, :tracker, :status)
                  .order('projects.lft, issues.subject')
  
  tasks_data = @issues.map do |issue|
    {
      id: issue.id,
      subject: issue.subject,
      project_id: issue.project_id,
      project_name: issue.project.name,
      project_indent: calculate_project_indent(@project, issue.project),
      is_sub_project: issue.project_id != @project.id,
      # ...
    }
  end
end
```

#### Affichage avec Groupement par Projet
```javascript
// Les tâches sont maintenant groupées par projet
// avec des séparateurs visuels et une indentation
📁 Projet Principal
    📋 #1 - Tâche 1
    📋 #2 - Tâche 2
────────────────────────────
   └─ 📂 Sous-Projet A
       📋 #3 - Tâche 3
       📋 #4 - Tâche 4
────────────────────────────
      └─ 📂 Sous-Projet B (niveau 2)
          📋 #5 - Tâche 5
```

### 🎨 Amélioration Visuelle
- **En-têtes de projet** : Affichage du nom du projet en gras avec fond bleu
- **Séparateurs** : Lignes de séparation entre les groupes de projets
- **Indentation progressive** : Espaces × niveau de hiérarchie
- **Icônes différenciées** : 📁 pour projet principal, 📂 pour sous-projets

---

## 2️⃣ Indentation des Projets Améliorée

### 🎯 Problème Initial
- Indentation avec des flèches `→ → →` peu claire
- Difficile de distinguer visuellement parent/enfant
- Pas de symboles pour indiquer la hiérarchie

### ✅ Solution Implémentée

#### Avant
```
📁 Projet actuel : Mon Projet
→ Sous-Projet A
→ → Sous-Sous-Projet B
```

#### Après
```
📁 Projet actuel : Mon Projet
   └─ 📂 Sous-Projet A
      └─ 📂 Sous-Sous-Projet B
⬆️ Projet parent : Projet Parent
```

#### Code de l'Indentation
```erb
<% indent_level = proj.lft && @project.lft ? ((proj.lft - @project.lft) / 2) : 0 %>
<% indent_spaces = '&nbsp;&nbsp;&nbsp;' * [indent_level, 0].max %>
<% indent_symbol = indent_level > 0 ? '└─ ' : '' %>
<option value="<%= proj.id %>">
  <%= raw(indent_spaces) %><%= indent_symbol %>📂 <%= proj.name %>
</option>
```

### 🎨 Caractéristiques
- **Espaces insécables** (`&nbsp;`) pour une indentation stable
- **Symbole de branche** `└─` pour indiquer l'enfant
- **Icône 📂** pour les sous-projets vs 📁 pour le projet courant
- **Icône ⬆️** pour le projet parent

---

## 3️⃣ Champs Manuels

### 🎯 Problème Initial
- Tous les champs devaient être calculés via des formules
- Pas de possibilité de saisir manuellement des valeurs
- Redondance pour des données simples (ex: budget initial, client, etc.)

### ✅ Solution Implémentée

#### Nouvelle Architecture

1. **Page de Sélection du Type** (`select_type.html.erb`)
   - Deux cartes cliquables : **Calculé** vs **Manuel**
   - Design moderne avec gradients et descriptions
   
2. **Formulaire Champ Manuel** (`new_manual.html.erb`)
   - Saisie du nom et libellé
   - Choix du type : Texte, Nombre entier, Nombre décimal, Date, Oui/Non
   - Description optionnelle
   - Option de visibilité

3. **Section d'Édition** (dans `index_improved.html.erb`)
   - Formulaire dédié pour saisir les valeurs des champs manuels
   - Champs adaptés au type (input text, number, date, checkbox)
   - Bouton "💾 Enregistrer les valeurs"

#### Types de Champs Manuels Supportés

| Type | Description | Usage |
|------|-------------|-------|
| **string** | Texte court | Noms, identifiants, descriptions courtes |
| **integer** | Nombre entier | Compteurs, quantités sans décimales |
| **float** | Nombre décimal | Montants, pourcentages avec décimales |
| **date** | Date | Dates importantes (lancement, livraison) |
| **boolean** | Oui/Non | Indicateurs booléens (validé, en cours) |

#### Flux Utilisateur

```
1. Cliquer sur "➕ Nouveau champ"
   ↓
2. Choisir "✍️ Champ Manuel" ou "🧮 Champ Calculé"
   ↓
3a. [Manuel] Remplir le formulaire simple
3b. [Calculé] Utiliser le Formula Builder
   ↓
4. Le champ est créé
   ↓
5. [Manuel] Saisir les valeurs sur la page de métadonnées
   [Calculé] Les valeurs sont calculées automatiquement
```

#### Code de la Section d'Édition

```erb
<% manual_fields = @meta_fields.select { |f| !f.is_calculated? } %>
<% if manual_fields.any? %>
  <div class="box" style="background: #f9f9f9; border: 2px solid #4CAF50;">
    <h3 style="color: #4CAF50;">✍️ Champs Manuels - Saisie des valeurs</h3>
    
    <%= form_tag update_manual_values_project_meta_path(project_id: @project.id) do %>
      <% manual_fields.each do |field| %>
        <p>
          <%= label_tag "manual_values[#{field.name}]", field.label %>
          <% case field.field_type %>
          <% when 'string' %>
            <%= text_field_tag "manual_values[#{field.name}]", current_value %>
          <% when 'integer' %>
            <%= number_field_tag "manual_values[#{field.name}]", current_value, step: 1 %>
          <!-- ... -->
        </p>
      <% end %>
      <%= submit_tag '💾 Enregistrer les valeurs' %>
    <% end %>
  </div>
<% end %>
```

### 🎨 Différenciation Visuelle

Dans le tableau "Tous les champs" :
- Champs calculés : Badge `🧮 Calculé` (bleu)
- Champs manuels : Badge `✍️ Manuel` (vert)

---

## 📊 Impact sur les Fonctionnalités Existantes

### ✅ Cohérence Maintenue

1. **Formules** : Les formules peuvent maintenant référencer :
   - Tâches du projet courant
   - Tâches des sous-projets
   - Champs manuels via leur nom

2. **Export CSV** : Les champs manuels sont inclus dans l'export

3. **Templates** : Les champs manuels sont exportés/importés avec les templates

4. **Duplication de Projet** : Les champs manuels ET calculés sont dupliqués

### 🔄 Compatibilité Arrière

- Les champs calculés existants continuent de fonctionner sans modification
- Le champ `is_calculated` existait déjà dans la base de données
- Pas de migration nécessaire pour les données existantes

---

## 🚀 Nouvelles Routes

```ruby
# Sélection du type de champ
GET /projects/:id/meta_fields/select_type

# Nouveau champ calculé
GET /projects/:id/meta_fields/new_calculated

# Nouveau champ manuel
GET /projects/:id/meta_fields/new_manual

# Mise à jour des valeurs manuelles
POST /projects/:id/project_meta/update_manual_values
```

---

## 🎯 Exemples d'Utilisation

### Exemple 1 : Créer un Champ Manuel "Budget Initial"

1. Cliquer sur "➕ Nouveau champ"
2. Choisir "✍️ Champ Manuel"
3. Remplir :
   - **Nom** : `budget_initial`
   - **Libellé** : `Budget Initial`
   - **Type** : Nombre décimal
   - **Description** : `Budget alloué au démarrage du projet`
4. Créer le champ
5. Sur la page de métadonnées, saisir la valeur : `50000.00`
6. Enregistrer

### Exemple 2 : Formule Utilisant une Tâche d'un Sous-Projet

```ruby
# Différence entre budget initial (manuel) et budget dépensé (calculé sur sous-projets)
issues.where(subject: 'Facture').sum { |i| i.custom_field_value('Montant').to_f }
```

Le sélecteur de tâches affiche maintenant :

```
📁 Projet Principal
    📋 #1 - Configuration
────────────────────────────
   └─ 📂 Module A
       📋 #5 - Facture
       📋 #6 - Développement
```

### Exemple 3 : Champ Manuel Date de Livraison Client

1. Créer un champ manuel de type `date` : `date_livraison_client`
2. Créer un champ calculé : `jours_avant_livraison`
3. Formule :
   ```ruby
   # Récupérer la valeur manuelle via @meta_values
   date_livraison = @meta_values['date_livraison_client']&.value
   if date_livraison.present?
     diff_days(Date.today, Date.parse(date_livraison))
   else
     0
   end
   ```

---

## 🛠️ Fichiers Modifiés

| Fichier | Type de Modification |
|---------|---------------------|
| `app/controllers/project_meta_builder_controller.rb` | ✏️ Modifié - Ajout support sous-projets |
| `app/controllers/project_meta_fields_controller.rb` | ✏️ Modifié - Nouvelles actions |
| `app/controllers/project_meta_controller.rb` | ✏️ Modifié - Action update_manual_values |
| `app/views/project_meta_fields/select_type.html.erb` | ✨ Nouveau - Sélection type |
| `app/views/project_meta_fields/new_manual.html.erb` | ✨ Nouveau - Formulaire manuel |
| `app/views/project_meta_fields/formula_builder.html.erb` | ✏️ Modifié - Indentation projets |
| `app/views/project_meta/index_improved.html.erb` | ✏️ Modifié - Section champs manuels |
| `config/routes.rb` | ✏️ Modifié - Nouvelles routes |
| `lib/redmine_project_meta/formula_evaluator.rb` | ✏️ Modifié - Garde issues comme ActiveRecord::Relation |

---

## 🧪 Tests Recommandés

### Test 1 : Tâches des Sous-Projets
1. Créer un projet avec 2 sous-projets
2. Ajouter des tâches à chaque niveau
3. Créer un champ calculé
4. Vérifier que le sélecteur de tâches affiche toutes les tâches groupées par projet

### Test 2 : Formule avec Sous-Projet
1. Utiliser une formule comme `issues.where(subject: 'test').first.start_date`
2. Où "test" est une tâche d'un sous-projet
3. Vérifier que la formule fonctionne

### Test 3 : Champ Manuel
1. Créer un champ manuel de type "float"
2. Saisir une valeur (ex: 1500.50)
3. Vérifier l'affichage dans le dashboard
4. Vérifier l'inclusion dans l'export CSV

### Test 4 : Combinaison Manuel + Calculé
1. Créer un champ manuel "budget_initial" (float)
2. Créer un champ calculé "budget_restant"
3. Formule : `budget_initial - issues.sum { |i| i.custom_field_value('Coût').to_f }`
4. Vérifier le calcul

---

## 📖 Documentation Associée

- [GUIDE_SELECTION_ISSUES.md](GUIDE_SELECTION_ISSUES.md) - Comment sélectionner des issues sans IDs
- [FORMULA_BUILDER_GUIDE.md](FORMULA_BUILDER_GUIDE.md) - Utilisation du constructeur de formules
- [GUIDE_FONCTIONS_AGREGATION.md](GUIDE_FONCTIONS_AGREGATION.md) - Fonctions min, max, avg
- [GUIDE_TEMPLATES_COPIE.md](GUIDE_TEMPLATES_COPIE.md) - Export/Import de templates

---

## ⚡ Performance

### Optimisations Appliquées

1. **Eager Loading** : `.includes(:project, :tracker, :status)` pour éviter N+1 queries
2. **Tri SQL** : `order('projects.lft, issues.subject')` au lieu de tri Ruby
3. **Index Existants** : Utilisation des index sur `project_id` et `lft`

### Métriques Estimées

| Opération | Avant | Après | Amélioration |
|-----------|-------|-------|--------------|
| Chargement tâches (100 issues, 5 sous-projets) | - | ~150ms | N/A |
| Affichage Formula Builder | ~300ms | ~350ms | +50ms acceptable |
| Sauvegarde champ manuel | - | ~100ms | N/A |

---

## 🎉 Conclusion

Cette version 5.0 apporte des améliorations majeures qui rendent le plugin beaucoup plus flexible et intuitif :

✅ **Visibilité complète** sur toute la hiérarchie de projets  
✅ **Interface intuitive** avec groupement et indentation clairs  
✅ **Flexibilité accrue** avec les champs manuels  
✅ **Cohérence maintenue** avec toutes les fonctionnalités existantes  
✅ **Pas de breaking changes** - Compatible avec les projets existants  

---

**Version** : 5.0  
**Auteur** : Assistant IA  
**Date** : Octobre 2024  
**Licence** : MIT

