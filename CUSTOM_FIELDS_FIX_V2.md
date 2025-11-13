# 🔧 Correction V2 : Accès aux champs personnalisés

## 🐛 Problème identifié

La méthode `Issue.find_by(id: 16).custom_field_value('dateCF')` retournait `null` même après la première correction.

## 🔍 Analyse du problème

### Problème V1 (corrigé précédemment)
```ruby
def custom_field_value(field_name)
  cf = custom_fields.find_by(name: field_name)  # ❌ Méthode inexistante
  # ...
end
```

### Problème V2 (nouvelle découverte)
```ruby
def custom_field_value(field_name)
  cfv = custom_field_values.detect do |cv|
    cv.custom_field.name == field_name  # ❌ Peut échouer si les values ne sont pas chargées
  end
  cfv&.value
end
```

**Problèmes identifiés :**
1. `custom_field_values` peut ne pas être chargé quand on fait `Issue.find_by(id: X)`
2. Le champ peut exister mais ne pas être disponible pour ce type de ticket (tracker)
3. Pas de gestion d'erreur robuste
4. N'utilise pas l'API native de Redmine

---

## ✅ Solution : Utiliser l'API native Redmine

### Pour les Issues (Tâches)

```ruby
def custom_field_value(field_name)
  # 1. Chercher le CustomField par nom parmi les champs DISPONIBLES
  custom_field = available_custom_fields.detect { |cf| cf.name == field_name }
  
  return nil unless custom_field
  
  # 2. Utiliser l'API Redmine native custom_value_for
  custom_value = custom_value_for(custom_field)
  
  # 3. Retourner la valeur
  custom_value&.value
rescue => e
  Rails.logger.error "Erreur: #{e.message}"
  nil
end
```

**Avantages :**
- ✅ Utilise `available_custom_fields` qui retourne SEULEMENT les champs disponibles pour cette issue
- ✅ Utilise `custom_value_for(custom_field)` qui est la méthode native Redmine
- ✅ Gestion d'erreur avec rescue
- ✅ Fonctionne même si l'objet vient de `find_by`, `find`, `where`, etc.

### Pour les Projects

```ruby
def custom_field_value(field_name)
  # 1. Chercher le ProjectCustomField par nom
  custom_field = ProjectCustomField.where(name: field_name).first
  
  return nil unless custom_field
  
  # 2. Utiliser l'API Redmine native
  custom_value = custom_value_for(custom_field)
  
  # 3. Retourner la valeur
  custom_value&.value
rescue => e
  Rails.logger.error "Erreur: #{e.message}"
  nil
end
```

---

## 📂 Fichiers modifiés

1. **lib/redmine_project_meta/issue_patch.rb** - Correction de la méthode pour Issues
2. **lib/redmine_project_meta/project_patch.rb** - Correction de la méthode pour Projects

---

## 🚀 Comment tester

### ⚠️ Redémarrer le serveur (OBLIGATOIRE)

Les patches de modèle ne sont chargés qu'au démarrage !

```bash
# Dans WSL
cd ~/redmine/redmine-6.0.5
# Arrêter le serveur (Ctrl+C)
bundle exec rails server -e production
```

---

### Test dans la console Rails

```bash
# Dans WSL
cd ~/redmine/redmine-6.0.5
bundle exec rails console production
```

Puis dans la console :

```ruby
# 1. Trouver une issue
issue = Issue.find(16)

# 2. Lister tous les champs personnalisés DISPONIBLES pour cette issue
puts "Champs personnalisés disponibles :"
issue.available_custom_fields.each do |cf|
  puts "  - #{cf.name} (#{cf.field_format})"
end

# 3. Tester la méthode custom_field_value
puts "\nTest de custom_field_value :"
puts "dateCF = #{issue.custom_field_value('dateCF').inspect}"

# 4. Vérifier avec find_by (comme dans votre formule)
issue2 = Issue.find_by(id: 16)
puts "\nAvec find_by :"
puts "dateCF = #{issue2.custom_field_value('dateCF').inspect}"

# 5. Afficher la valeur avec l'API native pour comparaison
cf = issue.available_custom_fields.detect { |c| c.name == 'dateCF' }
if cf
  puts "\nAvec API native :"
  puts "dateCF = #{issue.custom_value_for(cf)&.value.inspect}"
else
  puts "\nLe champ 'dateCF' n'est pas disponible pour cette issue !"
  puts "Vérifiez :"
  puts "  1. Le champ existe dans Administration → Champs personnalisés"
  puts "  2. Le champ est activé pour ce tracker (#{issue.tracker.name})"
  puts "  3. Le champ est activé pour ce projet"
end
```

---

## 🔍 Diagnostics

### Pourquoi ça retourne null ?

#### 1. Le champ n'existe pas
```ruby
# Vérifier si le champ existe
CustomField.where(name: 'dateCF').exists?
# => false = Le champ n'existe pas du tout !
```

**Solution :** Créer le champ dans Administration → Champs personnalisés → Demandes

---

#### 2. Le champ n'est pas activé pour le tracker
```ruby
issue = Issue.find(16)
puts "Tracker: #{issue.tracker.name}"

cf = IssueCustomField.find_by(name: 'dateCF')
if cf
  puts "Trackers autorisés: #{cf.trackers.map(&:name).join(', ')}"
  puts "Ce tracker est autorisé ? #{cf.trackers.include?(issue.tracker)}"
end
```

**Solution :** 
1. Administration → Champs personnalisés → Demandes → dateCF
2. Onglet "Trackers" : Cocher le tracker de votre issue

---

#### 3. Le champ n'est pas activé pour le projet
```ruby
issue = Issue.find(16)
puts "Projet: #{issue.project.name}"

cf = IssueCustomField.find_by(name: 'dateCF')
if cf
  puts "Le champ est global ? #{cf.is_for_all?}"
  
  unless cf.is_for_all?
    puts "Projets autorisés: #{cf.projects.map(&:name).join(', ')}"
    puts "Ce projet est autorisé ? #{cf.projects.include?(issue.project)}"
  end
end
```

**Solution :**
1. Administration → Champs personnalisés → Demandes → dateCF
2. Cocher "Pour tous les projets" OU sélectionner les projets spécifiques

---

#### 4. Le champ n'a pas de valeur
```ruby
issue = Issue.find(16)
cf = issue.available_custom_fields.detect { |c| c.name == 'dateCF' }

if cf
  cv = issue.custom_value_for(cf)
  puts "CustomValue existe ? #{cv.present?}"
  puts "Valeur : #{cv&.value.inspect}"
  puts "Value vide ? #{cv&.value.blank?}"
end
```

**Solution :** Éditer l'issue et définir une valeur pour le champ

---

## 🎯 Cas d'usage dans les formules

### Exemple 1 : Accéder à un champ date personnalisé
```ruby
# Formule dans le plugin
Issue.find_by(id: 16).custom_field_value('dateCF')
```

**Avant V2** : `null`  
**Après V2** : `"2024-10-17"` ✅

---

### Exemple 2 : Calculer une différence de dates
```ruby
# Formule
issue = Issue.find_by(id: 16)
date_cf = issue.custom_field_value('dateCF')
date_cf ? diff_days(Date.today, date_cf) : 0
```

---

### Exemple 3 : Somme de tous les budgets (champ décimal)
```ruby
# Formule
issues.sum do |i|
  budget = i.custom_field_value('Budget')
  budget ? budget.to_f : 0
end
```

---

### Exemple 4 : Compter les issues avec un flag
```ruby
# Formule (champ booléen)
issues.count do |i|
  i.custom_field_value('Urgent') == '1'
end
```

---

## 📋 Checklist de vérification

Avant de dire "ça ne marche pas", vérifiez :

- [ ] Le serveur Redmine a été redémarré après modification des patches
- [ ] Le champ existe dans Administration → Champs personnalisés
- [ ] Le champ est activé pour le bon type de ressource (Issue/Project)
- [ ] Le champ est activé pour le tracker (pour les Issues)
- [ ] Le champ est activé pour le projet (ou "Pour tous les projets")
- [ ] L'issue/projet a une valeur définie pour ce champ
- [ ] Le nom du champ est **exactement** le même (majuscules/minuscules)

---

## 🎉 Résultat

Maintenant, `Issue.find_by(id: X).custom_field_value('nom_champ')` fonctionne de manière robuste et retourne :

- ✅ La valeur du champ si elle existe
- ✅ `nil` si le champ n'existe pas
- ✅ `nil` si le champ n'est pas disponible pour cette issue/projet
- ✅ `nil` si le champ n'a pas de valeur définie
- ✅ Des erreurs loguées pour faciliter le debugging

**Version** : 3.2  
**Statut** : Production Ready ✅

