# Résumé du Plugin Redmine Project Meta

## Vue d'ensemble

Le plugin **Redmine Project Meta** permet de gérer des métadonnées personnalisées au niveau des projets Redmine, avec des capacités avancées de calcul et de génération automatique de tâches.

## Problème résolu

Les champs personnalisés natifs de Redmine ont plusieurs limitations :
1. Pas de calculs automatiques basés sur les tâches
2. Impossibilité d'agréger des données de tâches au niveau projet
3. Pas de génération automatique de tâches basée sur des conditions
4. Pas de suivi automatique des retards et pénalités

Ce plugin résout tous ces problèmes.

## Fonctionnalités principales

### 1. Champs de métadonnées calculés
- Créez des champs qui calculent automatiquement leurs valeurs
- Utilisez des formules Ruby pour des calculs complexes
- Agrégez des données depuis les tâches vers le projet
- Types de champs supportés : texte, entier, décimal, booléen, date, calculé

### 2. Génération automatique de tâches
- Définissez des règles pour créer des tâches automatiquement
- Conditions basées sur des formules Ruby
- Personnalisez le sujet, la description, le tracker et la priorité
- Contrôle des doublons

### 3. Calcul de pénalités de retard
- Calcul automatique des jours de retard
- Calcul des pénalités basées sur les retards
- Agrégation au niveau projet

### 4. Métriques standard
Le plugin calcule automatiquement :
- Total des jours de retard
- Nombre de tâches en retard
- Taux d'achèvement du projet
- Pénalités totales

## Architecture

### Modèles
- **ProjectMetaField** : Définition des champs de métadonnées
- **ProjectMetaValue** : Valeurs stockées des métadonnées
- **SpawnedTaskRule** : Règles de génération de tâches
- **ProjectMetaCalculator** : Moteur de calcul

### Composants principaux
- **FormulaEvaluator** : Évalue les formules Ruby de manière sécurisée
- **TaskSpawner** : Génère les tâches selon les règles
- **Hooks** : Intégration avec Redmine pour recalcul automatique
- **Patches** : Extensions des modèles Project et Issue

### Interface utilisateur
- Page principale des métadonnées avec résumé
- Gestion des champs de métadonnées
- Gestion des règles de génération de tâches
- Affichage dans la vue du projet

## Cas d'usage typiques

### 1. Suivi des retards
```ruby
# Champ : total_retards
issues.sum { |i| [i.calculate_delay_days, 0].max }
```

### 2. Calcul des pénalités
```ruby
# Champ : penalites_totales
issues.sum do |i|
  penalty = i.custom_field_value('montant_penalite').to_f
  delay = i.calculate_delay_days
  delay > 0 ? delay * penalty : 0
end
```

### 3. Taux d'avancement pondéré
```ruby
# Champ : avancement_pondere
total = issues.sum { |i| i.estimated_hours.to_f }
done = issues.where(status: IssueStatus.where(is_closed: true))
            .sum { |i| i.estimated_hours.to_f }
total > 0 ? (done / total * 100).round(2) : 0
```

### 4. Génération de rapport automatique
```ruby
# Condition de règle
count_delayed_tasks > 5

# Sujet de la tâche
"Alerte : {nombre_taches_retard} tâches en retard"
```

## API disponible dans les formules

### Variables globales
- `issues` : Collection des tâches du projet
- `project` : Objet projet

### Méthodes helper
- `sum_custom_field(field_name)` : Somme d'un champ personnalisé
- `avg_custom_field(field_name)` : Moyenne d'un champ
- `count_with_condition { |i| ... }` : Compte avec condition
- `sum_penalties(penalty_field)` : Somme des pénalités
- `count_delayed_tasks` : Nombre de tâches en retard
- `total_delay_days` : Total des jours de retard

### Méthodes sur Issue
- `calculate_delay_days` : Jours de retard
- `calculate_penalty(amount)` : Calcul de pénalité
- `custom_field_value(name)` : Valeur d'un champ personnalisé

## Permissions

- **view_project_meta** : Voir les métadonnées
- **manage_project_meta** : Gérer les métadonnées

## Localisation

Support complet en français et anglais.

## Points techniques importants

### Sécurité
- Les formules sont évaluées dans un binding sécurisé
- Contexte d'évaluation limité pour éviter les injections
- Permissions Redmine respectées

### Performance
- Calcul à la demande avec cache
- Index de base de données optimisés
- Hooks efficaces pour recalcul automatique

### Extensibilité
- Architecture modulaire
- Facile d'ajouter de nouveaux types de champs
- API claire pour les formules

## Fichiers importants

```
redmine_project_meta/
├── init.rb                          # Initialisation du plugin
├── app/
│   ├── models/                      # Modèles de données
│   ├── controllers/                 # Contrôleurs
│   └── views/                       # Vues ERB
├── lib/
│   └── redmine_project_meta/        # Logique métier
│       ├── formula_evaluator.rb     # Évaluateur de formules
│       ├── task_spawner.rb          # Générateur de tâches
│       ├── project_patch.rb         # Extension de Project
│       └── issue_patch.rb           # Extension d'Issue
├── config/
│   ├── locales/                     # Traductions
│   └── routes.rb                    # Routes
├── db/
│   └── migrate/                     # Migrations
└── doc/
    └── USAGE_FR.md                  # Guide d'utilisation

```

## Prochaines étapes pour l'utilisateur

1. **Installation** : Suivez `INSTALLATION_FR.md`
2. **Configuration** : Activez le module dans vos projets
3. **Utilisation** : Consultez `doc/USAGE_FR.md` pour les exemples
4. **Personnalisation** : Créez vos propres champs et règles

## Support et contribution

- Documentation complète en français
- Exemples d'utilisation fournis
- Architecture claire pour les contributions
- Tests unitaires à venir

## Compatibilité

- Redmine 6.0.5+
- Ruby 2.7+
- Rails 6.1+
- Compatible avec d'autres plugins Redmine

---

**Note** : Ce plugin répond exactement aux exigences spécifiées dans le fichier rules.txt :
- ✅ Champs personnalisés au niveau projet
- ✅ Calculs basés sur les tâches
- ✅ Génération automatique de tâches
- ✅ Calcul de pénalités de retard
- ✅ Métadonnées de projet (retards, etc.)
- ✅ Référencement dynamique des champs
- ✅ Interface en français
- ✅ Inspiré de computed_custom_field mais amélioré

