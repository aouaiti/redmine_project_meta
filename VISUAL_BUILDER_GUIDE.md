# 🎨 Guide de l'Éditeur Visuel de Formules

## 🎯 Ce qui a changé

### ❌ AVANT : Code Ruby compliqué
```ruby
issues.sum { |i| (i.custom_field_value('budget') || 0).to_f }
```

### ✅ MAINTENANT : Interface visuelle en 4 étapes

1. **Cliquez** sur l'opération que vous voulez (Somme, Moyenne, etc.)
2. **Choisissez** la source (Tâches ou Projet)
3. **Sélectionnez** le champ dans une liste visuelle
4. **C'est créé !** La formule est générée automatiquement

---

## 🚀 Comment utiliser l'éditeur visuel

### Étape 1 : Choisir l'opération

Vous avez 6 opérations disponibles :

| Opération | Description | Exemple d'utilisation |
|-----------|-------------|----------------------|
| ➕ **Somme** | Additionner des valeurs | Total des heures estimées |
| 🔢 **Compter** | Nombre d'éléments | Nombre de tâches |
| 📊 **Moyenne** | Valeur moyenne | Moyenne des notes de satisfaction |
| ⬇️ **Minimum** | Plus petite valeur | Date de début la plus ancienne |
| ⬆️ **Maximum** | Plus grande valeur | Plus gros budget |
| ⚙️ **Personnalisé** | Formule avancée | Pour les experts |

### Étape 2 : Choisir la source

**📋 Tâches du projet**
- Calculer sur toutes les tâches
- Accès aux champs des demandes/issues
- Possibilité de filtrer

**📁 Projet**
- Propriétés du projet lui-même
- Champs personnalisés du projet
- Métadonnées existantes

### Étape 3 : Sélectionner le champ

L'interface affiche **TOUS** les champs disponibles organisés par catégories :

#### Pour les tâches :
- **Champs standard** : Sujet, Description, Dates, % Réalisé, Temps estimé...
- **Champs personnalisés** : Tous vos champs custom créés dans Redmine

#### Pour le projet :
- **Champs standard** : Nom, Identifiant, Description, Dates...
- **Champs personnalisés** : Vos champs custom du projet
- **Métadonnées** : Autres champs méta déjà créés

### Étape 4 : Filtrer (optionnel)

Si vous travaillez sur les tâches, vous pouvez filtrer :
- ⏰ **Seulement les tâches en retard**
- 📊 **Par statut** (Nouveau, En cours, Fermé, etc.)
- 🏷️ **Par tracker** (Bug, Fonctionnalité, Support, etc.)

---

## 💡 Exemples pratiques

### Exemple 1 : Total des heures estimées

```
1. Cliquez sur "➕ Somme"
2. Choisissez "📋 Tâches du projet"
3. Sélectionnez "estimated_hours (Temps estimé)"
4. Aperçu : La valeur s'affiche immédiatement !
5. Cliquez sur "✅ Créer le champ"
```

**Résultat** : Vous obtenez automatiquement la somme de toutes les heures estimées !

### Exemple 2 : Nombre de bugs en retard

```
1. Cliquez sur "🔢 Compter"
2. Choisissez "📋 Tâches du projet"
3. Cochez "⏰ Seulement les tâches en retard"
4. Sélectionnez le filtre "Tracker : Bug"
5. Créez !
```

**Résultat** : Compteur automatique des bugs en retard !

### Exemple 3 : Budget moyen par tâche

```
1. Cliquez sur "📊 Moyenne"
2. Choisissez "📋 Tâches du projet"
3. Sélectionnez votre champ personnalisé "budget"
4. Créez !
```

**Résultat** : Calcul automatique du budget moyen !

### Exemple 4 : Date de début la plus ancienne

```
1. Cliquez sur "⬇️ Minimum"
2. Choisissez "📋 Tâches du projet"
3. Sélectionnez "start_date (Date début)"
4. Créez !
```

**Résultat** : Vous voyez la date de début la plus ancienne du projet !

---

## 🔍 Fonctionnalités avancées

### 🔎 Recherche de champs
En haut de la liste des champs, utilisez la barre de recherche pour filtrer rapidement.

### 👁️ Aperçu en temps réel
Dès que vous sélectionnez un champ, vous voyez :
- **La formule générée** (le code Ruby créé automatiquement)
- **Le résultat actuel** (calculé sur vos données)

### 📝 Suggestions automatiques
Le système suggère automatiquement :
- Un **nom de champ** approprié
- Un **libellé** descriptif
- Le **type de données** (entier, décimal, texte)

---

## 🎯 Avantages de l'éditeur visuel

| Avant | Maintenant |
|-------|------------|
| ❌ Écrire du code Ruby | ✅ Cliquer sur des boutons |
| ❌ Chercher les noms de champs | ✅ Tout est affiché |
| ❌ Risque d'erreurs de syntaxe | ✅ Formule générée automatiquement |
| ❌ Pas d'aperçu | ✅ Résultat instantané |
| ❌ Utiliser des IDs | ✅ Utilise des noms (fonctionne après clonage) |

---

## 🔧 Comment ça marche techniquement

### Utilisation de noms au lieu d'IDs

L'éditeur utilise toujours des **noms de champs** et jamais des IDs :

```ruby
# ✅ BON - Utilise le nom
custom_field_value('budget')

# ❌ MAUVAIS - Utilise l'ID
custom_value_for(123)
```

**Avantage** : Quand vous clonez un projet, les formules continuent de fonctionner !

### Génération intelligente de formules

L'éditeur génère du code Ruby optimisé :

```ruby
# Pour une somme avec filtre
issues.where(tracker: Tracker.where(name: 'Bug')).sum { |i| (i.estimated_hours || 0).to_f }

# Pour une moyenne
count = issues.count
count > 0 ? issues.sum { |i| (i.custom_field_value('note') || 0).to_f } / count.to_f : 0

# Pour un comptage avec condition
issues.select { |i| i.calculate_delay_days > 0 }.count
```

---

## 🐛 Dépannage

### L'aperçu n'affiche rien
- Vérifiez que vous avez des tâches dans votre projet
- Certains champs peuvent être vides sur toutes les tâches

### Le champ créé affiche 0
- Vérifiez que vos tâches ont bien des valeurs dans le champ sélectionné
- Cliquez sur "🔄 Recalculer" dans la page principale

### Je ne vois pas mon champ personnalisé
- Vérifiez que le champ est bien activé pour ce projet
- Rafraîchissez la page

---

## 🎓 Cas d'usage avancés

### Combiner plusieurs sources

Vous pouvez créer plusieurs champs et les utiliser ensemble :

1. Créez `total_heures_estimees` (somme des heures)
2. Créez `nombre_taches` (comptage)
3. Créez `heures_par_tache` (personnalisé) :
   ```ruby
   total = project.meta_field_value('total_heures_estimees').to_f
   count = project.meta_field_value('nombre_taches').to_i
   count > 0 ? total / count : 0
   ```

### Calculer des écarts

```ruby
# Écart entre date prévue et date réelle
date_prevue = project.custom_field_value('date_prevue')
date_reelle = project.custom_field_value('date_reelle')
(date_reelle.to_date - date_prevue.to_date).to_i
```

### Pourcentages

```ruby
# % de tâches en retard
total = issues.count
retard = issues.select { |i| i.calculate_delay_days > 0 }.count
total > 0 ? (retard.to_f / total * 100).round(2) : 0
```

---

## 🚀 Prochaines étapes

Maintenant que vous maîtrisez l'éditeur visuel :

1. **Créez vos premiers champs** avec les templates
2. **Explorez les filtres** pour des calculs plus précis
3. **Combinez les champs** pour des métriques avancées
4. **Partagez vos formules** avec votre équipe

---

## 📞 Support

Si vous rencontrez un problème :
1. Vérifiez ce guide
2. Consultez le `GUIDE_RAPIDE_UTILISATION.md`
3. Regardez les logs Redmine : `log/production.log`

**Astuce** : Commencez toujours par des opérations simples (Compter, Somme) avant de passer aux formules personnalisées !

---

**🎉 Profitez de votre nouvel éditeur visuel !**

