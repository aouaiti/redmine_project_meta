# 🧮 Guide du Créateur de Formule

## 🎯 Concept

Le créateur de formule fonctionne comme **Excel ou une calculatrice avancée** :
1. Vous sélectionnez des données (projets ou tâches)
2. Vous cliquez sur "Ajouter" pour insérer la référence
3. Vous utilisez +, -, *, / pour faire des calculs
4. La formule est construite automatiquement

## 📊 Interface

### Tableau de sélection (2 lignes)

#### Ligne 1 : Données du projet 📁
| Colonne 1 | Colonne 2 | Action |
|-----------|-----------|--------|
| Sélectionner le projet (actuel, parent, ou sous-projets) | Sélectionner un champ du projet | Bouton "➕ Ajouter" |

**Champs disponibles :**
- Champs standard : Nom, Identifiant, Dates...
- Champs personnalisés : Vos champs custom
- Métadonnées : Autres champs méta créés

#### Ligne 2 : Données des tâches 📋
| Colonne 1 | Colonne 2 | Action |
|-----------|-----------|--------|
| Sélectionner une tâche (du projet ou sous-projets) | Sélectionner un champ de la tâche | Bouton "➕ Ajouter" |

**Champs disponibles :**
- Champs standard : Sujet, Dates, % Réalisé, Temps estimé...
- Champs personnalisés : Vos champs custom de tâches

### Champ de calcul

En haut de l'interface, un **grand champ de texte** où votre formule se construit.

**Boutons d'opérateurs :**
- ➕ Addition
- ➖ Soustraction  
- ✖️ Multiplication
- ➗ Division
- ( ) Parenthèses
- 🗑️ Effacer

**Boutons de fonctions :**
- 📅 **diff_days** - Différence en jours entre 2 dates
- ➕ **sum** - Somme sur plusieurs tâches
- 📊 **avg** - Moyenne
- ⬇️ **min** - Minimum
- ⬆️ **max** - Maximum

## 💡 Exemples d'utilisation

### Exemple 1 : Calculer les jours de retard

**Objectif :** Date de fermeture - Date d'échéance

**Étapes :**
1. Ligne 2 (Tâche) : Sélectionnez une tâche
2. Ligne 2 (Champ) : Sélectionnez "Date de fermeture"
3. Cliquez "Ajouter" → `Issue.find_by(id: 123).closed_on` apparaît
4. Cliquez sur "➖ Soustraction"
5. Ligne 2 (Champ) : Sélectionnez "Date d'échéance"
6. Cliquez "Ajouter" → `Issue.find_by(id: 123).due_date` apparaît
7. Résultat final : La différence en jours !

**Note :** Utilisez plutôt la fonction `diff_days` pour les dates

### Exemple 2 : Utiliser diff_days pour les dates

**Objectif :** Jours entre la création du projet et la fermeture d'une tâche

**Étapes :**
1. Cliquez sur "📅 Différence en jours"
2. Template `diff_days(date1, date2)` apparaît
3. Sélectionnez `date1` dans le champ
4. Ligne 1 (Projet) : Projet actuel
5. Ligne 1 (Champ) : "Date de création"
6. Cliquez "Ajouter"
7. Sélectionnez `date2` dans le champ
8. Ligne 2 (Tâche) : Sélectionnez une tâche
9. Ligne 2 (Champ) : "Date de fermeture"
10. Cliquez "Ajouter"

**Résultat :** `diff_days(project.created_on, Issue.find_by(id: 123).closed_on)`

### Exemple 3 : Calculer une pénalité

**Objectif :** Jours de retard × Montant de la pénalité

**Étapes :**
1. Ligne 2 : Sélectionnez la tâche
2. Ligne 2 : Sélectionnez le champ custom "jours_retard"
3. Cliquez "Ajouter"
4. Cliquez "✖️ Multiplication"
5. Ligne 2 : Sélectionnez le champ custom "montant_penalite"
6. Cliquez "Ajouter"

**Résultat :** `Issue.find_by(id: 123).custom_field_value('jours_retard') * Issue.find_by(id: 123).custom_field_value('montant_penalite')`

### Exemple 4 : Budget avec pourcentage d'achèvement

**Objectif :** Budget du projet × (% Réalisé de la tâche / 100)

**Étapes :**
1. Ligne 1 : Projet actuel
2. Ligne 1 : Champ custom "budget"
3. Cliquez "Ajouter"
4. Cliquez "✖️ Multiplication"
5. Cliquez "("
6. Ligne 2 : Sélectionnez une tâche
7. Ligne 2 : "% Réalisé"
8. Cliquez "Ajouter"
9. Cliquez "➗ Division"
10. Tapez "100"
11. Cliquez ")"

**Résultat :** `project.custom_field_value('budget') * (Issue.find_by(id: 123).done_ratio / 100)`

### Exemple 5 : Accéder à un sous-projet

**Objectif :** Utiliser un champ d'un sous-projet

**Étapes :**
1. Ligne 1 (Projet) : Sélectionnez le sous-projet dans la liste déroulante
2. Ligne 1 (Champ) : Sélectionnez le champ voulu
3. Cliquez "Ajouter"

**Résultat :** `Project.find_by(id: 456).custom_field_value('budget_prevu')`

### Exemple 6 : Accéder au projet parent

**Objectif :** Comparer avec une valeur du projet parent

**Étapes :**
1. Ligne 1 (Projet) : Sélectionnez "↑ Projet parent"
2. Ligne 1 (Champ) : Sélectionnez le champ
3. Cliquez "Ajouter"
4. Ajoutez vos opérations
5. Ligne 1 (Projet) : Sélectionnez "Projet actuel"
6. Ligne 1 (Champ) : Même champ
7. Cliquez "Ajouter"

## 🔧 Fonctions disponibles

### diff_days(date1, date2)
Calcule la différence en jours entre deux dates.

**Syntaxe :**
```ruby
diff_days(date1, date2)
```

**Exemple :**
```ruby
diff_days(project.created_on, Issue.find_by(id: 123).closed_on)
# Retourne : 45 (45 jours de différence)
```

**Cas d'usage :**
- Calculer des retards
- Mesurer la durée d'un projet
- Comparer des délais

### sum, avg, min, max
Opérations sur plusieurs tâches.

**Exemple sum :**
```ruby
issues.sum { |i| i.estimated_hours }
```

**Exemple avg :**
```ruby
issues.sum { |i| i.done_ratio } / issues.count.to_f
```

## ⚠️ Important : Utilise des noms, pas des IDs

Le système utilise `find_by(id: ...)` au lieu de `find(id)` pour que ça fonctionne même si :
- Vous clonez le projet
- Les tâches sont déplacées
- Les IDs changent

**Meilleure pratique :** Utilisez plutôt les références relatives quand possible :
- `project` au lieu de `Project.find_by(id: X)`
- `issues.find_by(subject: 'Nom')` au lieu de `Issue.find_by(id: X)`

## 🎯 Opérateurs mathématiques

| Opérateur | Symbole | Exemple |
|-----------|---------|---------|
| Addition | + | `a + b` |
| Soustraction | - | `a - b` |
| Multiplication | * | `a * b` |
| Division | / | `a / b` |
| Parenthèses | ( ) | `(a + b) * c` |
| Modulo | % | `a % b` |
| Puissance | ** | `a ** 2` |

## 🧪 Tester votre formule

Avant de créer le champ, cliquez sur **"🔍 Tester la formule"** pour voir le résultat en temps réel.

Si une erreur apparaît :
- Vérifiez la syntaxe
- Assurez-vous que les tâches/projets existent
- Vérifiez que les champs ont des valeurs

## 📋 Workflow complet

```
1. Sélectionner données (projet ou tâche)
   ↓
2. Sélectionner le champ
   ↓
3. Cliquer "Ajouter" → Référence insérée
   ↓
4. Ajouter opérateurs (+, -, *, /)
   ↓
5. Répéter pour construire la formule
   ↓
6. Tester avec le bouton "🔍 Tester"
   ↓
7. Remplir nom et libellé
   ↓
8. Créer le champ !
```

## 💡 Astuces

### 1. Ordre des opérations
Utilisez des parenthèses pour contrôler l'ordre :
```ruby
(a + b) * c  # Différent de  a + b * c
```

### 2. Division par zéro
Protégez vos divisions :
```ruby
total > 0 ? value / total : 0
```

### 3. Valeurs nulles
Utilisez `.to_f` ou `.to_i` pour convertir :
```ruby
Issue.find_by(id: 123).estimated_hours.to_f
```

### 4. Dates nulles
La fonction `diff_days` gère automatiquement les dates nulles (retourne 0)

### 5. Accès aux sous-tâches
Cochez "Inclure les sous-tâches" pour accéder aux sous-tâches dans les listes

## 🐛 Dépannage

### "Undefined method"
→ Vérifiez que l'objet (projet/tâche) existe et a bien ce champ

### "nil can't be coerced"
→ Une valeur est nulle, ajoutez `.to_f` ou `.to_i`

### "No method 'custom_field_value'"
→ Vérifiez que le champ personnalisé existe et a le bon nom

### Résultat toujours 0
→ Vérifiez que les champs ont des valeurs dans votre projet

## 🎓 Exemples avancés

### Calcul de pénalité avec condition
```ruby
jours_retard = diff_days(Issue.find_by(id: 123).due_date, Issue.find_by(id: 123).closed_on)
jours_retard > 0 ? jours_retard * 100 : 0
```

### Pourcentage d'avancement pondéré
```ruby
(Issue.find_by(id: 123).done_ratio / 100) * project.custom_field_value('budget')
```

### Écart par rapport au parent
```ruby
project.custom_field_value('budget') - Project.find_by(id: parent_id).custom_field_value('budget')
```

---

**🎉 Vous êtes prêt à créer des formules complexes sans écrire de code Ruby directement !**

**Astuce finale :** Commencez simple, testez souvent, et construisez progressivement des formules plus complexes.

