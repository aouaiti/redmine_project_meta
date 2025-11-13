# 📋 Guide : Sélection Générique des Issues

> **Ce guide explique comment accéder aux données des issues sans utiliser d'IDs**  
> Utilisez des critères génériques pour que vos formules fonctionnent après la duplication de projet.

---

## 🎯 Principe de Base

**❌ NE PAS FAIRE** :
```ruby
Issue.find(123).start_date  # L'ID 123 ne sera pas le même après duplication !
```

**✅ À FAIRE** :
```ruby
issues.first.start_date  # Fonctionne toujours, quel que soit le projet
issues.where(subject: 'Ma tâche').first.start_date
```

---

## 📚 Table des Matières

1. [Sélection des Issues](#1-sélection-des-issues)
2. [Accès aux Champs Standard](#2-accès-aux-champs-standard)
3. [Accès aux Champs Personnalisés](#3-accès-aux-champs-personnalisés)
4. [Filtrage Avancé](#4-filtrage-avancé)
5. [Fonctions d'Agrégation](#5-fonctions-dagrégation)
6. [Exemples Pratiques](#6-exemples-pratiques)

---

## 1. Sélection des Issues

### 1.1 Sélection Simple

```ruby
# Première issue du projet
issues.first

# Dernière issue créée
issues.last

# Deuxième issue
issues.second

# Troisième issue
issues.third
```

### 1.2 Sélection par Critères

#### Par Sujet (Subject)
```ruby
# Issue avec un sujet exact
issues.where(subject: 'Configuration initiale').first

# Issue dont le sujet contient un texte
issues.where("subject LIKE ?", "%configuration%").first
```

#### Par Statut
```ruby
# Issues fermées
issues.where(status_id: 5).first  # 5 = Fermé (peut varier selon votre config)

# Meilleure approche : par nom de statut
issues.joins(:status).where(issue_statuses: { name: 'Fermé' }).first
```

#### Par Priorité
```ruby
# Issues haute priorité
issues.joins(:priority).where(enumerations: { name: 'Haute' }).first
```

#### Par Tracker
```ruby
# Issues de type "Tâche"
issues.joins(:tracker).where(trackers: { name: 'Tâche' }).first

# Issues de type "Bug"
issues.joins(:tracker).where(trackers: { name: 'Bug' }).first
```

#### Par Assigné
```ruby
# Issues assignées à un utilisateur spécifique
issues.joins(:assigned_to).where(users: { login: 'jdupont' }).first
```

---

## 2. Accès aux Champs Standard

Une fois une issue sélectionnée, vous pouvez accéder à ses champs :

### 2.1 Dates

```ruby
# Date de début
issues.first.start_date

# Date d'échéance
issues.first.due_date

# Date de création
issues.first.created_on

# Date de dernière mise à jour
issues.first.updated_on

# Date de clôture
issues.first.closed_on
```

### 2.2 Informations de Base

```ruby
# Sujet
issues.first.subject

# Description
issues.first.description

# ID du statut
issues.first.status_id

# Nom du statut
issues.first.status.name

# Pourcentage d'achèvement
issues.first.done_ratio

# Temps estimé (en heures)
issues.first.estimated_hours

# Priorité
issues.first.priority.name
```

### 2.3 Relations

```ruby
# Auteur
issues.first.author.login
issues.first.author.firstname
issues.first.author.lastname

# Assigné
issues.first.assigned_to&.login  # & pour éviter erreur si non assigné

# Tracker
issues.first.tracker.name

# Projet
issues.first.project.name
```

---

## 3. Accès aux Champs Personnalisés

### 3.1 Syntaxe de Base

```ruby
# Accès par nom du champ personnalisé
issues.first.custom_field_value('Budget')
issues.first.custom_field_value('Date de livraison')
issues.first.custom_field_value('Client')
```

### 3.2 Conversion de Types

#### Champ Numérique
```ruby
# Récupérer un champ numérique
issues.first.custom_field_value('Budget').to_f

# Somme de plusieurs budgets
issues.first.custom_field_value('Budget').to_f + 
issues.second.custom_field_value('Budget').to_f
```

#### Champ Date
```ruby
# Récupérer une date personnalisée
date_str = issues.first.custom_field_value('Date de livraison')
date = Date.parse(date_str) if date_str.present?

# Différence en jours avec aujourd'hui
diff_days(Date.today, issues.first.custom_field_value('Date de livraison'))
```

#### Champ Texte
```ruby
# Récupérer un texte
issues.first.custom_field_value('Client')

# Vérifier si vide
issues.first.custom_field_value('Client').present?
```

---

## 4. Filtrage Avancé

### 4.1 Conditions Multiples

```ruby
# Issues fermées ET haute priorité
issues.joins(:status, :priority)
      .where(issue_statuses: { name: 'Fermé' })
      .where(enumerations: { name: 'Haute' })
      .first

# Issues de type "Bug" NON fermées
issues.joins(:tracker, :status)
      .where(trackers: { name: 'Bug' })
      .where.not(issue_statuses: { name: 'Fermé' })
      .first
```

### 4.2 Filtrage par Date

```ruby
# Issues créées ce mois
issues.where('created_on >= ?', Date.today.beginning_of_month).first

# Issues en retard (due_date dépassée)
issues.where('due_date < ?', Date.today).first

# Issues avec date d'échéance cette semaine
issues.where(due_date: Date.today.beginning_of_week..Date.today.end_of_week).first
```

### 4.3 Tri

```ruby
# Trier par date de création (plus récent d'abord)
issues.order(created_on: :desc).first

# Trier par date d'échéance (plus proche d'abord)
issues.order(:due_date).first

# Trier par priorité
issues.joins(:priority).order('enumerations.position DESC').first
```

---

## 5. Fonctions d'Agrégation

### 5.1 Compter

```ruby
# Nombre total d'issues
issues.count

# Nombre d'issues fermées
issues.joins(:status).where(issue_statuses: { name: 'Fermé' }).count

# Nombre d'issues en retard
issues.where('due_date < ?', Date.today).count
```

### 5.2 Somme

```ruby
# Somme des temps estimés
issues.sum(:estimated_hours)

# Somme des budgets (champ personnalisé)
issues.sum { |i| i.custom_field_value('Budget').to_f }
```

### 5.3 Minimum / Maximum / Moyenne

```ruby
# Date d'échéance la plus proche
min(issues.map(&:due_date).compact)

# Date d'échéance la plus éloignée
max(issues.map(&:due_date).compact)

# Pourcentage d'achèvement moyen
avg(issues.map(&:done_ratio))
```

---

## 6. Exemples Pratiques

### Exemple 1 : Retard Maximum
**Objectif** : Calculer le plus grand retard en jours

```ruby
issues.map { |i| 
  if i.due_date && i.due_date < Date.today
    (Date.today - i.due_date).to_i 
  else 
    0 
  end 
}.max || 0
```

### Exemple 2 : Budget Total Dépensé
**Objectif** : Additionner tous les budgets des issues

```ruby
issues.sum { |i| i.custom_field_value('Budget').to_f }
```

### Exemple 3 : Nombre de Jours Avant Livraison
**Objectif** : Jours entre aujourd'hui et la date de livraison de la première tâche

```ruby
date_livraison = issues.first.custom_field_value('Date de livraison')
if date_livraison.present?
  diff_days(Date.today, date_livraison)
else
  0
end
```

### Exemple 4 : Taux d'Achèvement Global
**Objectif** : Pourcentage moyen d'achèvement de toutes les issues

```ruby
avg(issues.map(&:done_ratio))
```

### Exemple 5 : Issues en Retard avec Client Spécifique
**Objectif** : Compter les issues en retard pour un client donné

```ruby
issues.where('due_date < ?', Date.today)
      .select { |i| i.custom_field_value('Client') == 'Acme Corp' }
      .count
```

### Exemple 6 : Différence Entre Deux Dates Personnalisées
**Objectif** : Jours entre la date de début prévue et la date de début réelle

```ruby
date_prevue = issues.first.custom_field_value('Date début prévue')
date_reelle = issues.first.custom_field_value('Date début réelle')

if date_prevue.present? && date_reelle.present?
  diff_days(date_prevue, date_reelle)
else
  0
end
```

### Exemple 7 : Première Issue Non Fermée
**Objectif** : Trouver la première issue qui n'est pas encore fermée

```ruby
issue = issues.joins(:status)
              .where.not(issue_statuses: { name: 'Fermé' })
              .order(:created_on)
              .first

issue&.subject || 'Aucune'
```

### Exemple 8 : Budget Moyen par Type
**Objectif** : Calculer le budget moyen des issues de type "Tâche"

```ruby
taches = issues.joins(:tracker).where(trackers: { name: 'Tâche' })
budgets = taches.map { |t| t.custom_field_value('Budget').to_f }

if budgets.any?
  avg(budgets)
else
  0
end
```

---

## 🛡️ Bonnes Pratiques

### ✅ À FAIRE

1. **Toujours vérifier l'existence avant d'accéder**
   ```ruby
   issue = issues.where(subject: 'Ma tâche').first
   if issue
     issue.start_date
   else
     Date.today
   end
   ```

2. **Utiliser `.to_f` pour les champs numériques**
   ```ruby
   issues.first.custom_field_value('Budget').to_f
   ```

3. **Utiliser `.present?` pour vérifier si une valeur existe**
   ```ruby
   if issues.first.custom_field_value('Client').present?
     # ...
   end
   ```

4. **Utiliser `&.` (safe navigation) pour éviter les erreurs**
   ```ruby
   issues.first&.assigned_to&.login  # Ne plante pas si assigned_to est nil
   ```

### ❌ À ÉVITER

1. **Ne jamais utiliser d'IDs directement**
   ```ruby
   Issue.find(123)  # ❌ Mauvais
   ```

2. **Ne pas oublier la conversion de type**
   ```ruby
   issues.first.custom_field_value('Budget')  # ❌ Retourne une String
   issues.first.custom_field_value('Budget').to_f  # ✅ Retourne un Float
   ```

3. **Ne pas accéder aux relations sans vérifier**
   ```ruby
   issues.first.assigned_to.login  # ❌ Erreur si non assigné
   issues.first.assigned_to&.login  # ✅ Retourne nil si non assigné
   ```

---

## 🔍 Débogage

### Afficher toutes les issues
```ruby
issues.map(&:subject)  # Liste des sujets
```

### Afficher tous les champs personnalisés d'une issue
```ruby
issues.first.custom_field_values.map { |cfv| [cfv.custom_field.name, cfv.value] }
```

### Vérifier si un champ personnalisé existe
```ruby
issues.first.available_custom_fields.map(&:name)
```

---

## 📖 Ressources Complémentaires

- [Guide des Fonctions d'Agrégation](GUIDE_FONCTIONS_AGREGATION.md)
- [Guide du Formula Builder](FORMULA_BUILDER_GUIDE.md)
- [Guide d'Export CSV](GUIDE_EXPORT_CSV.md)
- [Documentation Redmine - Issue API](https://www.redmine.org/projects/redmine/wiki/Rest_Issues)

---

## 💡 Astuce Finale

**Testez vos formules avec le bouton "Tester la formule" !**

Le constructeur de formules vous permet de tester vos expressions avant de les enregistrer. Utilisez cette fonctionnalité pour :
- Vérifier que votre sélection d'issues fonctionne
- Confirmer que les champs personnalisés existent
- Déboguer les erreurs de syntaxe

---

**Version** : 1.0  
**Dernière mise à jour** : Octobre 2024  
**Plugin** : Redmine Project Meta  
**Compatibilité** : Redmine 6.0+

