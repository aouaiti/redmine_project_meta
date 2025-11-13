# 📦 Guide : Templates et Copie de Projet

## 🎯 Fonctionnalités disponibles

1. **Copie automatique** lors de la duplication de projet Redmine
2. **Export de template** pour sauvegarder vos configurations
3. **Import de template** pour réutiliser vos configurations

---

## 🔄 1. Copie automatique lors de la duplication

### Comment ça marche ?

Lorsque vous dupliquez un projet dans Redmine, **tous les champs de métadonnées et leurs formules sont automatiquement copiés** dans le nouveau projet.

### Étapes

1. **Dans Redmine** : Administration → Projets
2. **Sélectionner** votre projet source
3. **Actions** → **Copier le projet**
4. **Configurer** le nouveau projet (nom, identifiant, etc.)
5. **Créer** → Les métadonnées sont automatiquement copiées ! ✅

### Ce qui est copié

- ✅ Tous les champs de métadonnées
- ✅ Les formules complètes
- ✅ Les descriptions
- ✅ Les paramètres (calculé, visible, position)
- ✅ Les règles de génération de tâches

### Ce qui N'est PAS copié

- ❌ Les valeurs calculées (elles seront recalculées automatiquement)

---

## 📦 2. Export de Template

### À quoi ça sert ?

Créer un fichier JSON contenant tous vos champs et formules pour :
- Sauvegarder votre configuration
- Partager avec d'autres projets
- Créer une bibliothèque de templates réutilisables

### Comment exporter ?

1. **Aller sur** : Projet → Métadonnées
2. **Cliquer** : Bouton bleu **"📦 Exporter Template"**
3. **Télécharger** : Un fichier JSON se télécharge

**Nom du fichier** : `template_meta_[projet]_[date].json`

### Contenu du template

```json
{
  "version": "1.0",
  "exported_at": "2024-10-17T15:30:00Z",
  "source_project": {
    "identifier": "mon-projet",
    "name": "Mon Projet"
  },
  "meta_fields": [
    {
      "name": "budget_total",
      "label": "Budget Total",
      "field_type": "float",
      "formula": "issues.sum { |i| (i.custom_field_value('Budget') || 0).to_f }",
      "description": "Somme de tous les budgets",
      "is_calculated": true,
      "is_visible": true,
      "position": 0
    }
  ]
}
```

---

## 📥 3. Import de Template

### Comment importer ?

1. **Aller sur** : Projet → Métadonnées
2. **Cliquer** : Bouton orange **"📥 Importer Template"**
3. **Sélectionner** votre fichier JSON
4. **Choisir** : Écraser les champs existants ou non
5. **Cliquer** : **"✅ Importer"**

### Options d'import

#### Option 1 : Ne pas écraser (par défaut)
- Seuls les nouveaux champs seront créés
- Les champs existants avec le même nom sont ignorés
- **Sûr** : Aucune perte de données

#### Option 2 : Écraser les champs existants
- Les champs avec le même nom sont mis à jour
- Les formules sont remplacées
- ⚠️ **Attention** : Les modifications existantes seront perdues

---

## 🔧 4. Ajustement des formules après import

### Problème : IDs de tâches spécifiques

Si vos formules contiennent des références à des tâches spécifiques :

```ruby
❌ Issue.find_by(id: 16).custom_field_value('Budget')
```

Ces IDs ne seront pas valides dans le nouveau projet !

### Solutions

#### Solution 1 : Références génériques (RECOMMANDÉ)

Au lieu d'utiliser des IDs, utilisez des critères génériques :

```ruby
✅ issues.first.custom_field_value('Budget')
✅ issues.where(subject: 'Ma tâche').first.custom_field_value('Budget')
✅ issues.where(tracker: Tracker.find_by(name: 'Bug')).first.custom_field_value('Budget')
```

**Avantages** :
- Fonctionne dans n'importe quel projet
- Pas besoin d'ajuster après copie/import
- Plus maintenable

#### Solution 2 : Modifier manuellement les IDs

Si vous devez absolument utiliser des IDs :

1. **Noter les IDs** des tâches dans le nouveau projet
2. **Éditer chaque champ** contenant des IDs
3. **Remplacer** les anciens IDs par les nouveaux
4. **Tester** la formule

---

## 💡 Cas d'usage pratiques

### Cas 1 : Template de suivi budgétaire

**Créer une fois, réutiliser partout**

1. Créer un projet "Template Budget"
2. Définir vos champs :
   - Budget total
   - Budget moyen
   - Budget minimum
   - Budget maximum
   - Écart budgétaire
3. Exporter le template
4. Importer dans tous vos nouveaux projets

---

### Cas 2 : Templates par type de projet

**Exemple** : Différents templates selon le type de projet

**Template "Développement Web"** :
- Nombre de bugs
- Taux de couverture de tests
- Temps de développement
- Vélocité de l'équipe

**Template "Marketing"** :
- Budget dépensé
- ROI
- Nombre de campagnes
- Taux de conversion

**Template "Infrastructure"** :
- Uptime
- Nombre d'incidents
- Temps de résolution moyen
- Coût mensuel

---

### Cas 3 : Partage entre équipes

1. **Équipe A** crée un template performant
2. **Export** → Partage du fichier JSON par email/drive
3. **Équipe B** importe dans leurs projets
4. Toutes les équipes utilisent les mêmes métriques ✅

---

## ⚠️ Bonnes pratiques

### 1. Nommer vos champs de manière descriptive

❌ `field1`, `calc2`, `data`
✅ `budget_total`, `nombre_bugs`, `taux_achevement`

**Pourquoi** : Plus facile à comprendre dans le template

---

### 2. Documenter vos formules

Toujours remplir le champ **Description** :

```
Budget Total
Description: Somme de tous les budgets des tâches du projet, 
             incluant les sous-projets
```

**Pourquoi** : Les autres comprennent comment ça fonctionne

---

### 3. Éviter les IDs hardcodés

Au lieu de :
```ruby
Issue.find_by(id: 16).custom_field_value('Budget')
```

Utiliser :
```ruby
issues.where(subject: 'Budget initial').first.custom_field_value('Budget')
```

**Pourquoi** : Fonctionne après copie/import

---

### 4. Tester après import

1. **Importer** le template
2. **Cliquer** sur "🔄 Recalculer"
3. **Vérifier** que toutes les valeurs sont correctes
4. **Corriger** si nécessaire

---

### 5. Versionner vos templates

Gardez plusieurs versions de vos templates :

```
template_meta_budget_v1_2024-01-15.json
template_meta_budget_v2_2024-03-20.json
template_meta_budget_v3_2024-10-17.json
```

**Pourquoi** : Retour en arrière possible si besoin

---

## 📊 Exemple complet : Template Budget Projet

### Étape 1 : Créer les champs dans un projet template

```ruby
# 1. Budget Total
issues.sum { |i| (i.custom_field_value('Budget') || 0).to_f }

# 2. Budget Moyen
budgets = issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?)
budgets.any? ? budgets.sum / budgets.size.to_f : 0

# 3. Budget Minimum
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?).min || 0

# 4. Budget Maximum
issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?).max || 0

# 5. Nombre de tâches budgétisées
issues.count { |i| (i.custom_field_value('Budget') || 0).to_f > 0 }

# 6. Écart budgétaire
budget_projet = project.custom_field_value('Budget Total Alloué').to_f
budget_utilise = issues.sum { |i| (i.custom_field_value('Budget') || 0).to_f }
budget_projet - budget_utilise
```

### Étape 2 : Exporter

Cliquer sur "📦 Exporter Template"

### Étape 3 : Utiliser dans un nouveau projet

1. Créer le nouveau projet
2. Activer le module "Métadonnées de projet"
3. Créer un champ personnalisé "Budget" pour les tâches (si pas déjà fait)
4. Créer un champ personnalisé "Budget Total Alloué" pour le projet
5. Importer le template
6. Remplir le budget total alloué du projet
7. Ajouter des budgets aux tâches
8. Cliquer sur "🔄 Recalculer"
9. ✅ Toutes les métriques s'affichent !

---

## 🔍 Dépannage

### L'import échoue

**Vérifications** :
1. Le fichier est bien au format JSON
2. Le fichier n'est pas corrompu
3. Vous avez les permissions nécessaires
4. Le module est activé dans le projet

### Les formules ne fonctionnent pas après import

**Solutions** :
1. Vérifier que les champs personnalisés existent
2. Vérifier les noms des champs (sensibles à la casse)
3. Cliquer sur "🔄 Recalculer"
4. Vérifier les logs du serveur

### Les valeurs affichent "N/A"

**Causes possibles** :
1. Les formules n'ont pas encore été calculées → Cliquer sur "🔄 Recalculer"
2. Les champs référencés n'existent pas
3. Les tâches n'ont pas de valeurs pour les champs personnalisés

---

## 🎉 Résumé

### Copie automatique
- ✅ Fonctionne lors de la duplication Redmine
- ✅ Aucune action nécessaire
- ✅ Tout est préservé

### Templates
- ✅ Export en 1 clic
- ✅ Import en quelques secondes
- ✅ Réutilisable à l'infini
- ✅ Partageable entre équipes

### Bonnes pratiques
- ✅ Noms descriptifs
- ✅ Documentation complète
- ✅ Références génériques (pas d'IDs)
- ✅ Tests après import

**Maintenant vous pouvez créer des templates réutilisables et gagner un temps fou ! 🚀**

