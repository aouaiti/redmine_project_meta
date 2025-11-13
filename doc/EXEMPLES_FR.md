# Exemples pratiques - Redmine Project Meta

## Table des matières

1. [Calcul de pénalités de retard](#1-calcul-de-pénalités-de-retard)
2. [Suivi des retards par département](#2-suivi-des-retards-par-département)
3. [Génération de rapports automatiques](#3-génération-de-rapports-automatiques)
4. [Calcul du taux d'avancement pondéré](#4-calcul-du-taux-davancement-pondéré)
5. [Suivi budgétaire](#5-suivi-budgétaire)
6. [Alertes de risque](#6-alertes-de-risque)

---

## 1. Calcul de pénalités de retard

### Contexte
Vous gérez un projet avec des délais stricts. En cas de retard, une pénalité de 100€ par jour s'applique à chaque tâche.

### Configuration

#### Étape 1 : Créer un champ personnalisé pour les tâches

**Administration** > **Champs personnalisés** > **Demandes** > **Nouveau champ**
- Nom : `montant_penalite`
- Format : Décimal
- Valeur par défaut : 100

#### Étape 2 : Créer les champs méta

**Champ 1 : Jours de retard totaux**
```
Nom : total_retards
Libellé : Total des jours de retard
Type : Entier
Champ calculé : ✓
Formule :
```
```ruby
issues.sum { |i| [i.calculate_delay_days, 0].max }
```

**Champ 2 : Pénalités totales**
```
Nom : penalites_totales
Libellé : Pénalités totales (€)
Type : Décimal
Champ calculé : ✓
Formule :
```
```ruby
issues.sum do |issue|
  penalty_amount = issue.custom_field_value('montant_penalite').to_f
  delay = issue.calculate_delay_days
  delay > 0 ? delay * penalty_amount : 0
end
```

**Champ 3 : Nombre de tâches en retard**
```
Nom : nombre_taches_retard
Libellé : Tâches en retard
Type : Entier
Champ calculé : ✓
Formule :
```
```ruby
count_delayed_tasks
```

### Résultat
Les métadonnées afficheront :
- Total des jours de retard : **45 jours**
- Pénalités totales : **4 500 €**
- Tâches en retard : **12**

---

## 2. Suivi des retards par département

### Contexte
Vous souhaitez suivre les retards par département (via une catégorie de tâche).

### Configuration

#### Créer un champ personnalisé
- Nom : `departement`
- Format : Liste
- Valeurs possibles : IT, RH, Finance, Marketing

#### Créer un champ méta pour chaque département

**Retards IT**
```ruby
issues.select { |i| i.custom_field_value('departement') == 'IT' }
      .sum { |i| [i.calculate_delay_days, 0].max }
```

**Retards RH**
```ruby
issues.select { |i| i.custom_field_value('departement') == 'RH' }
      .sum { |i| [i.calculate_delay_days, 0].max }
```

**Département le plus en retard**
```ruby
deps = ['IT', 'RH', 'Finance', 'Marketing']
deps.max_by do |dep|
  issues.select { |i| i.custom_field_value('departement') == dep }
        .sum { |i| [i.calculate_delay_days, 0].max }
end
```

---

## 3. Génération de rapports automatiques

### Contexte
Vous voulez créer automatiquement une tâche de rapport hebdomadaire si des retards sont détectés.

### Configuration

**Règle de génération de tâche**

```
Nom : Rapport hebdomadaire de retards
Description : Génère un rapport si des retards > 5 jours sont détectés

Condition :
```
```ruby
total_delay_days > 5
```

```
Sujet de la tâche :
```
```
📊 Rapport de retards - Semaine {current_week}
```

```
Description de la tâche :
```
```
## Rapport de retards du projet

**Résumé :**
- Total des jours de retard : {total_retards}
- Nombre de tâches en retard : {nombre_taches_retard}
- Pénalités totales : {penalites_totales} €

**Actions requises :**
1. Analyser les causes des retards
2. Mettre en place des actions correctives
3. Informer les parties prenantes

**Date de génération :** {current_date}
```

```
Tracker : Rapport
Priorité : Haute
Actif : ✓
Autoriser les doublons : ✗
```

---

## 4. Calcul du taux d'avancement pondéré

### Contexte
Vous voulez calculer l'avancement du projet en fonction du temps estimé de chaque tâche.

### Configuration

**Champ méta : Avancement pondéré**
```
Nom : avancement_pondere
Libellé : Avancement pondéré (%)
Type : Décimal
Formule :
```
```ruby
total_estimated = issues.sum { |i| i.estimated_hours.to_f }
return 0 if total_estimated == 0

closed_estimated = issues.where(status: IssueStatus.where(is_closed: true))
                        .sum { |i| i.estimated_hours.to_f }

(closed_estimated / total_estimated * 100).round(2)
```

**Champ méta : Heures restantes**
```
Nom : heures_restantes
Libellé : Heures restantes
Type : Décimal
Formule :
```
```ruby
total = issues.sum { |i| i.estimated_hours.to_f }
done = issues.where(status: IssueStatus.where(is_closed: true))
            .sum { |i| i.estimated_hours.to_f }
total - done
```

---

## 5. Suivi budgétaire

### Contexte
Chaque tâche a un coût. Vous voulez suivre le budget consommé vs. prévu.

### Configuration

#### Créer des champs personnalisés
- `budget_prevu` (Décimal)
- `cout_reel` (Décimal)

#### Créer les champs méta

**Budget total prévu**
```ruby
sum_custom_field('budget_prevu')
```

**Coût total réel**
```ruby
sum_custom_field('cout_reel')
```

**Écart budgétaire**
```ruby
sum_custom_field('cout_reel') - sum_custom_field('budget_prevu')
```

**Taux de dépassement (%)**
```ruby
prevu = sum_custom_field('budget_prevu')
return 0 if prevu == 0

reel = sum_custom_field('cout_reel')
((reel - prevu) / prevu * 100).round(2)
```

#### Règle d'alerte budgétaire
```
Condition :
```
```ruby
prevu = sum_custom_field('budget_prevu')
reel = sum_custom_field('cout_reel')
prevu > 0 && (reel / prevu) > 1.1  # Dépassement de 10%
```

```
Sujet : ⚠️ Alerte budgétaire - Dépassement détecté
Description :
```
```
Le budget du projet est dépassé !

Budget prévu : {budget_total_prevu} €
Coût réel : {cout_total_reel} €
Dépassement : {taux_depassement}%

Une révision budgétaire est nécessaire.
```

---

## 6. Alertes de risque

### Contexte
Identifier automatiquement les projets à risque et créer des tâches d'alerte.

### Configuration

**Champ méta : Score de risque**
```ruby
score = 0

# Risque de retard (40 points max)
delayed_ratio = issues.count > 0 ? count_delayed_tasks.to_f / issues.count : 0
score += (delayed_ratio * 40).to_i

# Risque budgétaire (30 points max)
prevu = sum_custom_field('budget_prevu')
if prevu > 0
  reel = sum_custom_field('cout_reel')
  budget_ratio = [(reel - prevu) / prevu, 0].max
  score += (budget_ratio * 30).to_i
end

# Risque de charge (30 points max)
total_estimated = issues.sum { |i| i.estimated_hours.to_f }
if total_estimated > 0
  remaining = issues.where.not(status: IssueStatus.where(is_closed: true))
                   .sum { |i| i.estimated_hours.to_f }
  # Si plus de 50% du temps reste et moins de 30% du temps total est écoulé
  time_ratio = remaining / total_estimated
  score += (time_ratio * 30).to_i if time_ratio > 0.7
end

[score, 100].min  # Maximum 100 points
```

**Règle : Alerte risque élevé**
```
Condition :
```
```ruby
project.meta_field_value('score_risque').to_i >= 60
```

```
Sujet : 🚨 URGENT - Projet à risque élevé
Description :
```
```
Le projet présente un niveau de risque élevé !

Score de risque : {score_risque}/100

**Indicateurs :**
- Retards : {nombre_taches_retard} tâches ({total_retards} jours)
- Budget : {taux_depassement}% de dépassement
- Taux d'achèvement : {taux_achevement}%

**Actions immédiates requises :**
1. Réunion d'urgence avec l'équipe
2. Analyse des causes racines
3. Plan d'action correctif
4. Communication aux parties prenantes

Cette tâche nécessite une attention immédiate.
```

```
Tracker : Alerte
Priorité : Immédiate
```

---

## Conseils généraux

### 1. Testez vos formules progressivement
Commencez par des formules simples et ajoutez de la complexité progressivement.

### 2. Utilisez les méthodes helper
Les méthodes comme `sum_custom_field`, `count_delayed_tasks` sont optimisées.

### 3. Gérez les cas limites
```ruby
# Toujours vérifier les divisions par zéro
total > 0 ? (value / total) : 0

# Vérifier l'existence des valeurs
field_value = issue.custom_field_value('field_name')
value = field_value ? field_value.to_f : 0
```

### 4. Utilisez les commentaires
```ruby
# Calculer le taux d'avancement
total = issues.count
closed = issues.where(status: IssueStatus.where(is_closed: true)).count

# Éviter la division par zéro
total > 0 ? (closed.to_f / total * 100).round(2) : 0
```

### 5. Recalcul manuel
N'oubliez pas de cliquer sur "Recalculer les métadonnées" après avoir modifié une formule.

---

## Besoin d'aide ?

Consultez la documentation complète dans `USAGE_FR.md` ou ouvrez un ticket pour des questions spécifiques.

