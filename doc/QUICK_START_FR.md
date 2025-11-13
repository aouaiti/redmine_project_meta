# Guide de démarrage rapide

## Installation en 5 minutes

### 1. Installation
```bash
cd /chemin/vers/redmine/plugins
git clone [url] redmine_project_meta
cd ..
RAILS_ENV=production rake redmine:plugins:migrate NAME=redmine_project_meta
touch tmp/restart.txt
```

### 2. Activation
- Allez dans votre projet
- **Paramètres** > **Modules** > Cochez **Métadonnées du projet**
- Cliquez sur **Enregistrer**

### 3. Premier champ méta

**Projet** > **Métadonnées** > **Nouveau champ méta**

Créons un champ simple pour compter les tâches en retard :

```
Nom : nombre_retards
Libellé : Nombre de tâches en retard
Type : Entier
Champ calculé : ✓
Formule : count_delayed_tasks
```

Cliquez sur **Enregistrer**.

### 4. Voir le résultat

- Retournez à **Métadonnées**
- Vous devriez voir la valeur calculée !

## Exemple complet : Suivi des retards avec pénalités

### Étape 1 : Créer un champ personnalisé pour les tâches

**Administration** > **Champs personnalisés** > **Demandes**

```
Nom : montant_penalite
Format : Décimal
Valeur par défaut : 100
```

### Étape 2 : Créer 3 champs méta

**Champ 1 : Jours de retard**
```
Nom : total_retards
Formule : issues.sum { |i| [i.calculate_delay_days, 0].max }
```

**Champ 2 : Pénalités**
```
Nom : penalites_totales
Formule :
issues.sum do |i|
  penalty = i.custom_field_value('montant_penalite').to_f
  delay = i.calculate_delay_days
  delay > 0 ? delay * penalty : 0
end
```

**Champ 3 : Compteur**
```
Nom : nombre_taches_retard
Formule : count_delayed_tasks
```

### Étape 3 : Créer une règle de génération de tâche

**Métadonnées** > **Gérer les règles** > **Nouvelle règle**

```
Nom : Alerte retards
Condition : count_delayed_tasks > 3
Sujet : ⚠️ Alerte : {nombre_taches_retard} tâches en retard
Description : 
Total de {total_retards} jours de retard
Pénalités : {penalites_totales} €
```

### C'est fait ! 🎉

Maintenant, dès qu'il y aura plus de 3 tâches en retard, une tâche d'alerte sera créée automatiquement.

## Méthodes helper disponibles

| Méthode | Description | Exemple |
|---------|-------------|---------|
| `count_delayed_tasks` | Nombre de tâches en retard | `count_delayed_tasks` |
| `total_delay_days` | Total des jours de retard | `total_delay_days` |
| `sum_custom_field('nom')` | Somme d'un champ | `sum_custom_field('budget')` |
| `avg_custom_field('nom')` | Moyenne d'un champ | `avg_custom_field('note')` |
| `issues.count` | Nombre total de tâches | `issues.count` |
| `issues.sum { }` | Somme personnalisée | `issues.sum { |i| i.estimated_hours.to_f }` |

## Variables dans les formules

- `issues` : Toutes les tâches du projet
- `project` : Le projet actuel

## Variables dans les sujets de tâches

Utilisez `{nom_du_champ}` pour insérer des valeurs :

```
Sujet : Rapport : {nombre_retards} retards, {penalites_totales}€
```

Deviendra :
```
Sujet : Rapport : 5 retards, 500€
```

## Astuces

### 1. Recalcul manuel
Cliquez sur **Recalculer les métadonnées** pour forcer une mise à jour.

### 2. Testez vos formules
Utilisez `rails console` pour tester vos formules avant de les mettre en production.

### 3. Consultez les logs
En cas de problème :
```bash
tail -f log/production.log | grep "ProjectMeta"
```

### 4. Permissions
N'oubliez pas de donner les permissions aux rôles appropriés :
- **Administration** > **Rôles et permissions** > Recherchez "project_meta"

## Exemples rapides de formules

### Taux d'achèvement
```ruby
total = issues.count
closed = issues.where(status: IssueStatus.where(is_closed: true)).count
total > 0 ? (closed.to_f / total * 100).round(2) : 0
```

### Budget total
```ruby
sum_custom_field('budget_prevu')
```

### Moyenne des notes
```ruby
avg_custom_field('satisfaction')
```

### Tâches critiques en retard
```ruby
issues.count do |i|
  i.priority.name == 'Urgent' && i.calculate_delay_days > 0
end
```

## Prochaines étapes

1. **Explorez** : Consultez `EXEMPLES_FR.md` pour plus d'exemples
2. **Approfondissez** : Lisez `USAGE_FR.md` pour la documentation complète
3. **Personnalisez** : Créez vos propres champs et règles selon vos besoins

## Besoin d'aide ?

- 📖 Documentation : `doc/USAGE_FR.md`
- 💡 Exemples : `doc/EXEMPLES_FR.md`
- 📦 Installation : `INSTALLATION_FR.md`
- 📝 Changelog : `CHANGELOG.md`

Bon démarrage ! 🚀

