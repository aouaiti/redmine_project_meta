# Changelog

Tous les changements notables de ce projet seront documentés dans ce fichier.

## [1.0.0] - 2025-10-17

### Ajouté
- Création initiale du plugin
- Gestion des champs de métadonnées personnalisés au niveau projet
- Calcul automatique des champs basés sur des formules Ruby
- Génération automatique de tâches basée sur des conditions
- Support des métriques standard :
  - Total des jours de retard
  - Nombre de tâches en retard
  - Taux d'achèvement
  - Pénalités totales
- Interface utilisateur complète pour gérer les champs et les règles
- Support multilingue (français et anglais)
- Documentation complète en français
- Exemples d'utilisation
- Hooks pour recalcul automatique lors de modifications de tâches

### Fonctionnalités principales
- **Champs méta calculés** : Créez des champs qui calculent automatiquement leurs valeurs
- **Agrégation de données** : Agrégez des données depuis les tâches vers le projet
- **Règles de génération de tâches** : Définissez des conditions pour créer automatiquement des tâches
- **Calcul de pénalités** : Calculez les pénalités de retard automatiquement
- **Formules personnalisées** : Utilisez Ruby pour créer des formules complexes

### Sécurité
- Évaluation sécurisée des formules dans un contexte limité
- Permissions Redmine standard respectées
- Validation des entrées utilisateur

### Performance
- Calcul optimisé des métadonnées
- Cache des valeurs calculées
- Index de base de données appropriés

