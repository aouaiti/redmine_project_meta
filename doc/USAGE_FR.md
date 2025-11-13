# Guide d'utilisation - Redmine Project Meta

## Introduction

Ce plugin permet de gérer des métadonnées personnalisées au niveau du projet, avec des calculs automatiques basés sur les tâches (issues) et la génération automatique de nouvelles tâches.

## Installation

1. Copiez le plugin dans le répertoire `plugins/redmine_project_meta`
2. Exécutez les migrations :
   ```bash
   rake redmine:plugins:migrate NAME=redmine_project_meta RAILS_ENV=production
   ```
3. Redémarrez Redmine
4. Activez le module "Métadonnées du projet" dans les paramètres du projet

## Configuration

### 1. Paramètres globaux

Dans **Administration** > **Plugins** > **Redmine Project Meta** > **Configure** :
- **Activer la génération automatique de tâches** : Permet de créer automatiquement des tâches basées sur des conditions
- **Activer le calcul des pénalités** : Calcule les pénalités de retard automatiquement

### 2. Configuration dans un projet

Allez dans votre projet > **Métadonnées** pour :
- Créer des champs de métadonnées personnalisés
- Définir des règles de génération de tâches
- Voir les métriques calculées

## Exemples d'utilisation

### Exemple 1 : Calculer les pénalités de retard

#### Étape 1 : Créer des champs personnalisés pour les tâches

Dans **Administration** > **Champs personnalisés** > **Tâches**, créez :
- `montant_penalite` (Type : Décimal) - Montant de la pénalité par jour de retard

#### Étape 2 : Créer un champ méta calculé

Dans **Projet** > **Métadonnées** > **Nouveau champ méta** :
- **Nom** : `penalites_totales`
- **Libellé** : "Pénalités totales"
- **Type** : Calculé
- **Champ calculé** : ✓
- **Formule** :
```ruby
issues.sum do |issue|
  penalty_amount = issue.custom_field_value('montant_penalite').to_f
  delay = issue.calculate_delay_days
  delay > 0 ? delay * penalty_amount : 0
end
```

### Exemple 2 : Compter les tâches en retard

Créer un champ méta calculé :
- **Nom** : `nombre_retards`
- **Libellé** : "Nombre de tâches en retard"
- **Type** : Entier
- **Formule** :
```ruby
issues.count { |i| i.calculate_delay_days > 0 }
```

### Exemple 3 : Générer automatiquement une tâche de rapport

Dans **Projet** > **Métadonnées** > **Gérer les règles de tâches** > **Nouvelle règle** :

- **Nom** : "Rapport de retard hebdomadaire"
- **Description** : "Crée un rapport si des retards sont détectés"
- **Condition** :
```ruby
count_delayed_tasks > 0
```
- **Sujet de la tâche** : "Rapport de retard : {nombre_taches_retard} tâches en retard"
- **Description de la tâche** :
```
Des retards ont été détectés dans le projet.
Total des jours de retard : {total_retards}
Pénalités totales : {penalites_totales}
```
- **Tracker** : Rapport
- **Priorité** : Haute
- **Actif** : ✓

### Exemple 4 : Calculer le taux d'avancement pondéré

```ruby
total_estimated = issues.sum { |i| i.estimated_hours.to_f }
total_completed = issues.where(status: IssueStatus.where(is_closed: true))
                       .sum { |i| i.estimated_hours.to_f }

total_estimated > 0 ? (total_completed / total_estimated * 100).round(2) : 0
```

## Variables disponibles dans les formules

### Variables globales
- `issues` : Collection de toutes les tâches du projet
- `project` : L'objet projet actuel

### Méthodes helper disponibles
- `sum_custom_field(field_name)` : Somme d'un champ personnalisé
- `avg_custom_field(field_name)` : Moyenne d'un champ personnalisé
- `count_with_condition { |i| condition }` : Compte avec condition
- `sum_penalties(penalty_field)` : Somme des pénalités
- `count_delayed_tasks` : Nombre de tâches en retard
- `total_delay_days` : Total des jours de retard

### Méthodes sur les issues
- `issue.calculate_delay_days` : Calcule les jours de retard
- `issue.calculate_penalty(penalty_amount)` : Calcule la pénalité
- `issue.custom_field_value(field_name)` : Récupère la valeur d'un champ

## Métriques standard

Le plugin calcule automatiquement ces métriques :
- **Total des jours de retard** : Somme de tous les jours de retard
- **Nombre de tâches en retard** : Compte des tâches fermées après la date d'échéance
- **Taux d'achèvement** : Pourcentage de tâches fermées
- **Pénalités totales** : Somme des pénalités (si activé)

## Conseils

1. **Testez vos formules** : Les formules sont évaluées en Ruby. Testez-les dans une console Ruby avant.
2. **Performances** : Les formules complexes peuvent ralentir le système. Optimisez-les si nécessaire.
3. **Sécurité** : Les formules sont évaluées dans un contexte limité pour la sécurité.
4. **Recalcul** : Cliquez sur "Recalculer les métadonnées" pour forcer un recalcul.

## Dépannage

### Les métadonnées ne se mettent pas à jour
- Vérifiez que le module est activé dans le projet
- Cliquez sur "Recalculer les métadonnées"
- Vérifiez les logs de Redmine pour les erreurs

### Les tâches ne sont pas générées
- Vérifiez que "Activer la génération automatique de tâches" est activé
- Vérifiez que la règle est active
- Vérifiez que la condition retourne `true`
- Consultez les logs pour les erreurs

### Erreur dans une formule
- Vérifiez la syntaxe Ruby
- Assurez-vous que les champs personnalisés existent
- Utilisez `.to_f` ou `.to_i` pour convertir les valeurs

## Support

Pour plus d'informations, consultez la documentation complète ou ouvrez un ticket sur le dépôt GitHub.

