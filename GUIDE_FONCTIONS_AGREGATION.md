# 📊 Guide des Fonctions d'Agrégation

## 🎯 Fonctions disponibles : Minimum, Maximum et Moyenne

Ce guide explique comment utiliser les fonctions d'agrégation dans vos formules de métadonnées.

---

## 📐 Les 3 fonctions principales

### 1. **MIN** - Trouver le minimum
### 2. **MAX** - Trouver le maximum  
### 3. **AVG** - Calculer la moyenne

---

## 🔢 1. MIN - Trouver la valeur minimale

### Concept
La fonction **MIN** trouve la **plus petite valeur** dans un ensemble de données.

### Syntaxe de base
```ruby
issues.map { |i| i.champ }.compact.min
```

### Décomposition :
- `issues` = Toutes les tâches du projet
- `.map { |i| i.champ }` = Extraire le champ de chaque tâche
- `.compact` = Retirer les valeurs nulles
- `.min` = Trouver le minimum

---

### ✅ Exemple 1 : Budget minimum

**Cas d'usage** : Trouver la tâche avec le plus petit budget

```ruby
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.compact.min
```

**Explication étape par étape** :

1. `issues` → Toutes les tâches
2. `.map { |i| ... }` → Pour chaque tâche `i`
3. `i.custom_field_value('Budget')` → Récupérer la valeur du champ "Budget"
4. `|| 0` → Si null, utiliser 0
5. `.to_f` → Convertir en nombre décimal
6. `.compact` → Retirer les valeurs nulles/vides
7. `.min` → Trouver le minimum

**Exemple de données** :
- Tâche 1 : Budget = 5000
- Tâche 2 : Budget = 3000
- Tâche 3 : Budget = 7000

**Résultat** : `3000.0` ✅

---

### ✅ Exemple 2 : Date la plus ancienne

**Cas d'usage** : Trouver la date de début la plus ancienne

```ruby
issues.map { |i| i.start_date }.compact.min
```

**Exemple de données** :
- Tâche 1 : start_date = 2024-01-15
- Tâche 2 : start_date = 2024-01-10
- Tâche 3 : start_date = 2024-01-20

**Résultat** : `2024-01-10` ✅

---

### ✅ Exemple 3 : Temps estimé minimum

```ruby
issues.map { |i| i.estimated_hours || 0 }.compact.min
```

**Résultat** : Le nombre d'heures le plus petit

---

## 📈 2. MAX - Trouver la valeur maximale

### Concept
La fonction **MAX** trouve la **plus grande valeur** dans un ensemble de données.

### Syntaxe de base
```ruby
issues.map { |i| i.champ }.compact.max
```

---

### ✅ Exemple 1 : Budget maximum

**Cas d'usage** : Trouver la tâche avec le plus gros budget

```ruby
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.compact.max
```

**Exemple de données** :
- Tâche 1 : Budget = 5000
- Tâche 2 : Budget = 3000
- Tâche 3 : Budget = 7000

**Résultat** : `7000.0` ✅

---

### ✅ Exemple 2 : Date la plus récente

**Cas d'usage** : Trouver la date d'échéance la plus lointaine

```ruby
issues.map { |i| i.due_date }.compact.max
```

**Exemple de données** :
- Tâche 1 : due_date = 2024-12-31
- Tâche 2 : due_date = 2024-11-15
- Tâche 3 : due_date = 2025-01-10

**Résultat** : `2025-01-10` ✅

---

### ✅ Exemple 3 : Pourcentage d'avancement maximum

```ruby
issues.map { |i| i.done_ratio || 0 }.compact.max
```

**Résultat** : Le pourcentage le plus élevé (ex: 100)

---

## 📊 3. AVG - Calculer la moyenne

### Concept
La fonction **AVG** (average) calcule la **valeur moyenne** d'un ensemble de données.

**Formule** : `moyenne = somme / nombre d'éléments`

### Syntaxe de base
```ruby
values = issues.map { |i| i.champ }.compact
values.any? ? values.sum / values.size.to_f : 0
```

---

### ✅ Exemple 1 : Budget moyen

**Cas d'usage** : Calculer le budget moyen de toutes les tâches

```ruby
budgets = issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?)
budgets.any? ? budgets.sum / budgets.size.to_f : 0
```

**Explication détaillée** :

1. **Étape 1** : Extraire tous les budgets
   ```ruby
   budgets = issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }
   ```

2. **Étape 2** : Retirer les valeurs à zéro
   ```ruby
   .reject(&:zero?)
   ```

3. **Étape 3** : Calculer la moyenne
   ```ruby
   budgets.any? ? budgets.sum / budgets.size.to_f : 0
   ```

**Exemple de données** :
- Tâche 1 : Budget = 5000
- Tâche 2 : Budget = 3000
- Tâche 3 : Budget = 7000

**Calcul** : `(5000 + 3000 + 7000) / 3 = 5000.0`

**Résultat** : `5000.0` ✅

---

### ✅ Exemple 2 : Temps estimé moyen

```ruby
hours = issues.map { |i| i.estimated_hours || 0 }.reject(&:zero?)
hours.any? ? hours.sum / hours.size.to_f : 0
```

**Exemple de données** :
- Tâche 1 : estimated_hours = 10
- Tâche 2 : estimated_hours = 5
- Tâche 3 : estimated_hours = 15

**Résultat** : `10.0` heures en moyenne

---

### ✅ Exemple 3 : Taux d'avancement moyen

```ruby
ratios = issues.map { |i| i.done_ratio || 0 }
ratios.any? ? ratios.sum / ratios.size.to_f : 0
```

**Exemple de données** :
- Tâche 1 : done_ratio = 100
- Tâche 2 : done_ratio = 50
- Tâche 3 : done_ratio = 75

**Résultat** : `75.0%` en moyenne

---

## 🎯 Cas d'usage combinés

### Exemple 1 : Statistiques complètes sur les budgets

```ruby
budgets = issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?)

if budgets.any?
  {
    min: budgets.min,
    max: budgets.max,
    avg: budgets.sum / budgets.size.to_f,
    total: budgets.sum
  }
else
  'Aucun budget défini'
end
```

**Résultat** :
```
min: 3000.0
max: 7000.0
avg: 5000.0
total: 15000.0
```

---

### Exemple 2 : Écart entre min et max

```ruby
budgets = issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?)
budgets.any? ? budgets.max - budgets.min : 0
```

**Résultat** : `4000.0` (écart entre 7000 et 3000)

---

### Exemple 3 : Jours entre la première et dernière tâche

```ruby
dates = issues.map { |i| i.start_date }.compact
dates.any? ? diff_days(dates.min, dates.max) : 0
```

**Résultat** : Nombre de jours entre la date de début la plus ancienne et la plus récente

---

## 🔍 Utilisation dans le créateur de formule

### Boutons disponibles

Lorsque vous créez un champ calculé, vous verrez ces boutons :

1. **⬇️ Minimum** : Insère un template pour trouver le minimum
2. **⬆️ Maximum** : Insère un template pour trouver le maximum
3. **📊 Moyenne** : Insère un template pour calculer la moyenne

### Ce qui est inséré :

#### Bouton Minimum
```ruby
issues.map { |i| i.field }.compact.min
```

#### Bouton Maximum
```ruby
issues.map { |i| i.field }.compact.max
```

#### Bouton Moyenne
```ruby
issues.sum { |i| i.field } / issues.count.to_f
```

**À faire après** : Remplacer `field` par le vrai champ !

---

## 📝 Templates prêts à l'emploi

### 1. Budget minimum/maximum/moyen

```ruby
# Minimum
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?).min || 0

# Maximum
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?).max || 0

# Moyenne
budgets = issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?)
budgets.any? ? budgets.sum / budgets.size.to_f : 0
```

---

### 2. Temps estimé minimum/maximum/moyen

```ruby
# Minimum
issues.map { |i| i.estimated_hours || 0 }.reject(&:zero?).min || 0

# Maximum
issues.map { |i| i.estimated_hours || 0 }.reject(&:zero?).max || 0

# Moyenne
hours = issues.map { |i| i.estimated_hours || 0 }.reject(&:zero?)
hours.any? ? hours.sum / hours.size.to_f : 0
```

---

### 3. Dates minimum/maximum

```ruby
# Date de début la plus ancienne
issues.map { |i| i.start_date }.compact.min

# Date d'échéance la plus lointaine
issues.map { |i| i.due_date }.compact.max

# Durée totale du projet (en jours)
start_dates = issues.map { |i| i.start_date }.compact
due_dates = issues.map { |i| i.due_date }.compact
start_dates.any? && due_dates.any? ? diff_days(start_dates.min, due_dates.max) : 0
```

---

### 4. Champ personnalisé date

```ruby
# Date minimum
dates = issues.map { |i| i.custom_field_value('Date limite') }.compact
dates.any? ? dates.min : nil

# Date maximum
dates = issues.map { |i| i.custom_field_value('Date limite') }.compact
dates.any? ? dates.max : nil

# Jours entre min et max
dates = issues.map { |i| i.custom_field_value('Date limite') }.compact
dates.any? && dates.size > 1 ? diff_days(dates.min, dates.max) : 0
```

---

## ⚠️ Pièges à éviter

### 1. Ne pas gérer les valeurs nulles

❌ **Mauvais** :
```ruby
issues.map { |i| i.custom_field_value('Budget').to_f }.min
```
**Problème** : Si `custom_field_value` retourne `nil`, `.to_f` donne 0, ce qui fausse le minimum !

✅ **Bon** :
```ruby
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?).min || 0
```

---

### 2. Oublier la conversion de type

❌ **Mauvais** :
```ruby
issues.map { |i| i.custom_field_value('Budget') }.compact.max
```
**Problème** : Compare des strings, pas des nombres ! "9" > "100" en tant que string !

✅ **Bon** :
```ruby
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.compact.max
```

---

### 3. Division par zéro pour la moyenne

❌ **Mauvais** :
```ruby
values.sum / values.size
```
**Problème** : Si `values` est vide, `size` = 0 → division par zéro !

✅ **Bon** :
```ruby
values.any? ? values.sum / values.size.to_f : 0
```

---

### 4. Ne pas utiliser `.to_f` pour la moyenne

❌ **Mauvais** :
```ruby
values.sum / values.size  # Division entière !
```
**Résultat** : `15 / 2 = 7` (au lieu de 7.5)

✅ **Bon** :
```ruby
values.sum / values.size.to_f
```
**Résultat** : `15 / 2.0 = 7.5`

---

## 📊 Exemples réels complets

### Exemple 1 : Dashboard de budget

Créez 4 champs calculés :

**Champ 1** : `budget_minimum`
```ruby
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?).min || 0
```

**Champ 2** : `budget_maximum`
```ruby
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?).max || 0
```

**Champ 3** : `budget_moyen`
```ruby
budgets = issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?)
budgets.any? ? budgets.sum / budgets.size.to_f : 0
```

**Champ 4** : `budget_total`
```ruby
issues.sum { |i| (i.custom_field_value('Budget') || 0).to_f }
```

**Résultat sur la page** :
```
Budget minimum : 3000 €
Budget maximum : 7000 €
Budget moyen : 5000 €
Budget total : 15000 €
```

---

### Exemple 2 : Statistiques de temps

**Champ 1** : `temps_moyen_par_tache`
```ruby
hours = issues.map { |i| i.estimated_hours || 0 }.reject(&:zero?)
hours.any? ? hours.sum / hours.size.to_f : 0
```

**Champ 2** : `tache_la_plus_longue`
```ruby
issues.map { |i| i.estimated_hours || 0 }.max || 0
```

**Champ 3** : `tache_la_plus_courte`
```ruby
issues.map { |i| i.estimated_hours || 0 }.reject(&:zero?).min || 0
```

---

### Exemple 3 : Analyse de dates

**Champ 1** : `premiere_date_debut`
```ruby
issues.map { |i| i.start_date }.compact.min
```

**Champ 2** : `derniere_date_echeance`
```ruby
issues.map { |i| i.due_date }.compact.max
```

**Champ 3** : `duree_projet_jours`
```ruby
start_dates = issues.map { |i| i.start_date }.compact
due_dates = issues.map { |i| i.due_date }.compact
start_dates.any? && due_dates.any? ? diff_days(start_dates.min, due_dates.max) : 0
```

---

## 🎓 Résumé

| Fonction | Usage | Formule type |
|----------|-------|--------------|
| **MIN** | Plus petite valeur | `array.compact.min` |
| **MAX** | Plus grande valeur | `array.compact.max` |
| **AVG** | Valeur moyenne | `array.sum / array.size.to_f` |

### Checklist avant d'utiliser :
- [ ] Gérer les valeurs nulles avec `|| 0` ou `.compact`
- [ ] Convertir en nombre avec `.to_f` ou `.to_i`
- [ ] Retirer les zéros si nécessaire avec `.reject(&:zero?)`
- [ ] Vérifier que le tableau n'est pas vide avec `.any?`
- [ ] Utiliser `.to_f` pour la moyenne (division décimale)

---

**Maintenant vous êtes prêt à créer des statistiques puissantes ! 🚀**

