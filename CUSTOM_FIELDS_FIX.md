# 🔧 Correction : Champs personnalisés retournaient null

## 🐛 Problème identifié

Les champs personnalisés (custom fields) de Redmine retournaient toujours `null` lors des calculs, alors que les champs built-in (dates, subject, etc.) fonctionnaient correctement.

## 🔍 Cause du problème

La méthode `custom_field_value(field_name)` dans `issue_patch.rb` et `project_patch.rb` utilisait une mauvaise approche pour accéder aux custom fields de Redmine.

### Ancien code (❌ ne fonctionnait pas)
```ruby
def custom_field_value(field_name)
  cf = custom_fields.find_by(name: field_name)  # ❌ Mauvaise méthode
  return nil unless cf
  
  custom_value = custom_field_values.detect { |v| v.custom_field_id == cf.id }
  custom_value&.value
end
```

**Pourquoi ça ne marchait pas :**
- `custom_fields.find_by(name: field_name)` ne fonctionne pas sur un Issue/Project
- `custom_fields` n'est pas une relation ActiveRecord avec un attribut `name`

### Nouveau code (✅ fonctionne)
```ruby
def custom_field_value(field_name)
  # Trouver le custom field value par le nom du champ
  cfv = custom_field_values.detect do |cv|
    cv.custom_field.name == field_name
  end
  
  return nil unless cfv
  
  # Retourner la valeur brute
  cfv.value
end
```

**Pourquoi ça marche :**
- `custom_field_values` est un array qui contient les valeurs
- Chaque élément a un `.custom_field` qui a le `.name`
- On itère directement sur les valeurs disponibles

---

## 📂 Fichiers modifiés

### 1. `lib/redmine_project_meta/issue_patch.rb`
Correction de la méthode `custom_field_value` pour les tâches (Issues)

### 2. `lib/redmine_project_meta/project_patch.rb`
Ajout de la méthode `custom_field_value` pour les projets

---

## ✅ Comment tester

### Test 1 : Champ personnalisé d'une tâche

1. **Créer un champ personnalisé pour les tâches** (si pas déjà fait) :
   - Administration → Champs personnalisés → Demandes
   - Nouveau champ : "Budget" (type : Décimal)
   - Activer pour votre projet

2. **Ajouter une valeur au champ** :
   - Ouvrir une tâche
   - Budget : `5000`
   - Sauvegarder

3. **Créer un champ calculé dans le plugin** :
   - Projet → Métadonnées → Nouveau champ
   - Sélectionner la tâche
   - Sélectionner le champ personnalisé "Budget"
   - Tester la formule

**Résultat attendu** : ✅ Affiche `5000` (et non `null`)

---

### Test 2 : Somme de tous les budgets

1. **Créer plusieurs tâches avec des budgets** :
   - Tâche 1 : Budget = 5000
   - Tâche 2 : Budget = 3000
   - Tâche 3 : Budget = 2000

2. **Créer un champ calculé** :
   - Formule : 
   ```ruby
   issues.sum { |i| (i.custom_field_value('Budget') || 0).to_f }
   ```

**Résultat attendu** : ✅ Affiche `10000`

---

### Test 3 : Champ personnalisé de projet

1. **Créer un champ personnalisé pour les projets** :
   - Administration → Champs personnalisés → Projets
   - Nouveau champ : "Budget Total" (type : Décimal)

2. **Définir la valeur** :
   - Projet → Paramètres → Informations
   - Budget Total : `50000`
   - Sauvegarder

3. **Créer un champ calculé** :
   - Formule :
   ```ruby
   project.custom_field_value('Budget Total')
   ```

**Résultat attendu** : ✅ Affiche `50000`

---

### Test 4 : Champ date personnalisé

1. **Créer un champ date personnalisé** :
   - "Date de livraison prévue" (type : Date)

2. **Ajouter à une tâche** :
   - Date de livraison prévue : 2024-12-31

3. **Calculer la différence avec aujourd'hui** :
   ```ruby
   diff_days(Date.today, issues.first.custom_field_value('Date de livraison prévue'))
   ```

**Résultat attendu** : ✅ Affiche le nombre de jours

---

## 🔄 Redémarrage nécessaire

```bash
# Redémarrer le serveur Redmine pour charger les changements
cd ~/redmine/redmine-6.0.5
bundle exec rails server -e production
```

⚠️ **Important** : Les patches de modèle ne sont chargés qu'au démarrage du serveur !

---

## 📊 Types de champs personnalisés supportés

Tous les types de champs personnalisés Redmine sont maintenant supportés :

| Type | Exemple | Formule |
|------|---------|---------|
| **Texte** | Description détaillée | `issues.first.custom_field_value('Description')` |
| **Entier** | Nombre d'heures | `issues.sum { \|i\| i.custom_field_value('Heures').to_i }` |
| **Décimal** | Budget | `issues.sum { \|i\| i.custom_field_value('Budget').to_f }` |
| **Date** | Date limite | `issues.first.custom_field_value('Date limite')` |
| **Booléen** | Urgent | `issues.count { \|i\| i.custom_field_value('Urgent') == '1' }` |
| **Liste** | Priorité client | `issues.map { \|i\| i.custom_field_value('Priorité') }` |

---

## 🎯 Exemples de formules utiles

### Budget total du projet
```ruby
issues.sum { |i| (i.custom_field_value('Budget') || 0).to_f }
```

### Nombre de tâches urgentes
```ruby
issues.count { |i| i.custom_field_value('Urgent') == '1' }
```

### Moyenne des évaluations
```ruby
total = issues.sum { |i| (i.custom_field_value('Évaluation') || 0).to_f }
count = issues.count { |i| i.custom_field_value('Évaluation').present? }
count > 0 ? total / count.to_f : 0
```

### Jours avant la date limite
```ruby
issue = issues.first
deadline = issue.custom_field_value('Date limite')
deadline ? diff_days(Date.today, deadline) : 0
```

### Liste des responsables
```ruby
issues.map { |i| i.custom_field_value('Responsable') }.compact.uniq.join(', ')
```

---

## 🐛 Debugging

Si les valeurs sont toujours null :

### 1. Vérifier que le champ existe
```ruby
# Dans la console Rails
issue = Issue.first
issue.custom_field_values.each do |cfv|
  puts "#{cfv.custom_field.name}: #{cfv.value}"
end
```

### 2. Vérifier le nom exact
Les noms doivent correspondre **exactement** (sensible à la casse)
- ✅ `'Budget'`
- ❌ `'budget'` (si le champ s'appelle "Budget")

### 3. Vérifier que le champ est activé pour le projet
- Projet → Paramètres → Informations
- Les champs doivent être cochés

### 4. Vérifier les logs
```bash
tail -f ~/redmine/redmine-6.0.5/log/production.log
```

---

## ✨ Avantages de cette correction

1. ✅ **Accès aux champs personnalisés** : Tous les custom fields fonctionnent
2. ✅ **Compatible Redmine** : Utilise l'API native de Redmine
3. ✅ **Performance** : Pas de requête SQL supplémentaire
4. ✅ **Type-safe** : Retourne null si le champ n'existe pas
5. ✅ **Flexible** : Fonctionne avec tous les types de champs

---

## 🎉 Résultat

Maintenant vous pouvez utiliser **tous les champs personnalisés** de votre Redmine dans vos formules de métadonnées !

Fini les valeurs `null` ! 🚀

