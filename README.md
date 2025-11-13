# Redmine Project Meta 🚀

Plugin Redmine pour gérer les métadonnées de projet avec **éditeur visuel de formules** et calculs automatiques.

## ✨ Nouveauté : Créateur de Formule !

**Construisez des formules comme dans Excel !**

**Tableau de sélection en 2 lignes :**
- **Ligne 1** : Projet (actuel/parent/sous-projets) → Champ → Bouton "Ajouter"
- **Ligne 2** : Tâche (du projet/sous-projets) → Champ → Bouton "Ajouter"

**Champ de calcul :**
- Les références s'ajoutent automatiquement
- Utilisez +, -, *, / pour calculer
- Fonction `diff_days(date1, date2)` pour les dates
- Testez avant de créer !

[📖 Voir le guide complet →](FORMULA_BUILDER_GUIDE.md)

## Fonctionnalités

- **🎨 Éditeur visuel de formules** : Créez des calculs sans écrire de code
- **📊 Dashboard moderne** : Cards colorées avec vos métriques en temps réel
- **🔄 Calcul automatique** : Mise à jour automatique après chaque modification
- **📋 Templates prédéfinis** : Retards, achèvement, heures... en 1 clic
- **🎯 Interface intuitive** : Fini les formulaires compliqués !
- **🔍 Aperçu instantané** : Voyez le résultat avant de créer le champ
- **🏷️ Utilise des noms** : Fonctionne après clonage de projet (pas d'IDs)

## Installation

1. Copiez le plugin dans le répertoire `plugins` de Redmine :
   ```
   cd /path/to/redmine/plugins
   git clone [url] redmine_project_meta
   ```

2. Installez les dépendances :
   ```
   bundle install
   ```

3. Exécutez les migrations :
   ```
   rake redmine:plugins:migrate NAME=redmine_project_meta RAILS_ENV=production
   ```

4. Redémarrez Redmine

## Configuration

1. Allez dans **Administration** > **Plugins** > **Redmine Project Meta** > **Configure**
2. Activez les fonctionnalités souhaitées
3. Dans un projet, allez dans **Métadonnées** pour configurer vos champs

## Exemples d'utilisation

### Calcul de pénalités de retard

```ruby
# Formule pour calculer les jours de retard
(date_resolution - date_debut).to_i

# Formule pour calculer la pénalité
jours_retard > 0 ? jours_retard * montant_penalite : 0
```

### Agrégation au niveau projet

```ruby
# Somme des pénalités de toutes les tâches
issues.sum { |i| i.custom_field_value('penalite').to_f }

# Nombre de tâches en retard
issues.count { |i| i.custom_field_value('jours_retard').to_i > 0 }
```

## Licence

MIT License

