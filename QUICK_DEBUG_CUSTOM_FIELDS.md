# 🔍 Debug rapide - Champs personnalisés retournent null

## ⚡ Problème
`Issue.find_by(id: 16).custom_field_value('dateCF')` retourne `null`

---

## 🔧 Solution rapide (3 étapes)

### 1. Redémarrer le serveur (OBLIGATOIRE)
```bash
# Dans WSL
cd ~/redmine/redmine-6.0.5
# Ctrl+C pour arrêter
bundle exec rails server -e production
```

---

### 2. Vérifier le nom EXACT du champ

```bash
# Console Rails
cd ~/redmine/redmine-6.0.5
bundle exec rails console production
```

```ruby
# Lister tous les champs personnalisés disponibles
issue = Issue.find(16)
puts "Champs disponibles pour l'issue #16 :"
issue.available_custom_fields.each do |cf|
  puts "  '#{cf.name}' (#{cf.field_format})"
end
```

**Important** : Le nom est sensible à la casse !
- ✅ `'dateCF'` si le champ s'appelle exactement "dateCF"
- ❌ `'DateCF'` si le champ s'appelle "dateCF"

---

### 3. Tester la méthode

```ruby
# Dans la console Rails
issue = Issue.find(16)

# Test 1
puts issue.custom_field_value('dateCF').inspect

# Test 2 - Avec find_by
issue2 = Issue.find_by(id: 16)
puts issue2.custom_field_value('dateCF').inspect
```

**Résultat attendu :**
- Si le champ existe et a une valeur : `"2024-10-17"` ✅
- Si le champ existe mais est vide : `nil` ou `""` ✅
- Si le champ n'existe pas : `nil` avec message dans les logs ✅

---

## 🐛 Si ça retourne toujours null

### Cause 1 : Le champ n'est pas activé pour le tracker

```ruby
# Vérifier
issue = Issue.find(16)
cf = IssueCustomField.find_by(name: 'dateCF')

if cf
  puts "Tracker de l'issue : #{issue.tracker.name}"
  puts "Trackers autorisés : #{cf.trackers.map(&:name).join(', ')}"
else
  puts "Le champ 'dateCF' n'existe pas !"
end
```

**Solution** :
1. Administration → Champs personnalisés → Demandes → dateCF
2. Onglet "Trackers" : Cocher le tracker de votre issue (Bug, Fonctionnalité, etc.)
3. Sauvegarder

---

### Cause 2 : Le champ n'est pas activé pour le projet

```ruby
cf = IssueCustomField.find_by(name: 'dateCF')
if cf && !cf.is_for_all?
  puts "Le champ est limité à certains projets"
  puts "Projets autorisés : #{cf.projects.map(&:name).join(', ')}"
end
```

**Solution** :
1. Administration → Champs personnalisés → Demandes → dateCF
2. Cocher "Pour tous les projets"
3. Sauvegarder

---

### Cause 3 : Le champ n'a pas de valeur

```ruby
issue = Issue.find(16)
cf = issue.available_custom_fields.detect { |c| c.name == 'dateCF' }

if cf
  cv = issue.custom_value_for(cf)
  if cv.nil? || cv.value.blank?
    puts "Le champ existe mais n'a pas de valeur !"
  else
    puts "Valeur : #{cv.value}"
  end
end
```

**Solution** :
1. Ouvrir l'issue #16
2. Remplir le champ "dateCF"
3. Sauvegarder

---

## ✅ Test final dans le plugin

Une fois que la console Rails affiche la bonne valeur :

1. **Projet → Métadonnées → Nouveau champ**
2. **Formule** :
```ruby
Issue.find_by(id: 16).custom_field_value('dateCF')
```
3. **Tester** : Devrait afficher la valeur ✅

---

## 📊 Types de champs et valeurs retournées

| Type | Valeur retournée | Exemple |
|------|------------------|---------|
| **Date** | String au format YYYY-MM-DD | `"2024-10-17"` |
| **Texte** | String | `"Description"` |
| **Entier** | String | `"42"` |
| **Décimal** | String | `"123.45"` |
| **Booléen** | String "0" ou "1" | `"1"` |
| **Liste** | String | `"Option1"` |

⚠️ **Important** : Toujours convertir avec `.to_f`, `.to_i`, etc. pour les calculs !

```ruby
# Correct
budget = issue.custom_field_value('Budget').to_f

# Incorrect (addition de strings)
budget = issue.custom_field_value('Budget')  # => "100"
budget + 50  # => Erreur ou comportement inattendu
```

---

## 🎯 Exemples de formules correctes

### Date
```ruby
date = Issue.find_by(id: 16).custom_field_value('dateCF')
date ? diff_days(Date.today, date) : 0
```

### Décimal/Entier
```ruby
budget = Issue.find_by(id: 16).custom_field_value('Budget')
budget ? budget.to_f : 0.0
```

### Booléen
```ruby
is_urgent = Issue.find_by(id: 16).custom_field_value('Urgent')
is_urgent == '1'
```

### Somme sur plusieurs issues
```ruby
issues.sum do |i|
  value = i.custom_field_value('Budget')
  value ? value.to_f : 0.0
end
```

---

## 🔥 One-liner pour tout vérifier

```ruby
# Console Rails
issue = Issue.find(16)
cf = issue.available_custom_fields.detect { |c| c.name == 'dateCF' }
puts cf ? "Champ OK: #{issue.custom_value_for(cf)&.value.inspect}" : "Champ 'dateCF' non disponible pour cette issue"
```

---

## 📝 Logs

Si vous avez encore des problèmes, vérifiez les logs :

```bash
# Dans WSL
tail -f ~/redmine/redmine-6.0.5/log/production.log
```

Cherchez les lignes avec "Erreur lors de l'accès au champ personnalisé"

---

**Si après tout ça, ça ne marche toujours pas** : Le champ n'existe probablement pas ou a un nom différent. Utilisez le one-liner ci-dessus pour lister TOUS les champs disponibles.

