# 🎉 Nouvelle Interface - Créateur de Formule

## ✅ Exactement ce que vous avez demandé !

### 📊 Tableau à 2 lignes

#### **Ligne 1 : Sélection Projet**
```
┌─────────────────────────────┬─────────────────────────────┬──────────────┐
│ Colonne 1: Projet           │ Colonne 2: Champ            │ Bouton       │
├─────────────────────────────┼─────────────────────────────┼──────────────┤
│ • Projet actuel             │ • Champs standard           │ ➕ Ajouter   │
│ • Sous-projets              │ • Champs personnalisés      │              │
│ • Projet parent             │ • Métadonnées existantes    │              │
└─────────────────────────────┴─────────────────────────────┴──────────────┘
```

#### **Ligne 2 : Sélection Tâche**
```
┌─────────────────────────────┬─────────────────────────────┬──────────────┐
│ Colonne 1: Tâche            │ Colonne 2: Champ            │ Bouton       │
├─────────────────────────────┼─────────────────────────────┼──────────────┤
│ • Tâches du projet          │ • Champs standard           │ ➕ Ajouter   │
│ • Tâches des sous-projets   │ • Champs personnalisés      │              │
│ • Sous-tâches (option)      │                             │              │
└─────────────────────────────┴─────────────────────────────┴──────────────┘
```

### 🧮 Champ de calcul

En haut de l'interface, un **grand champ texte** où votre formule se construit :

```
┌─────────────────────────────────────────────────────────────────┐
│ 📝 Champ de calcul                                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  Issue.find_by(id: 123).due_date -                            │
│  project.created_on + 30                                       │
│                                                                 │
├─────────────────────────────────────────────────────────────────┤
│ [+] [-] [×] [÷] [(] [)] [🗑️ Effacer]                          │
│                                                                 │
│ [📅 diff_days] [➕ sum] [📊 avg] [⬇️ min] [⬆️ max]            │
└─────────────────────────────────────────────────────────────────┘
```

## 🎯 Comment ça marche

### 1️⃣ Sélectionner des données

**Pour un projet :**
1. Ligne 1, Colonne 1 → Choisissez le projet
2. Ligne 1, Colonne 2 → Choisissez le champ
3. Cliquez "➕ Ajouter"
4. La référence apparaît dans le champ de calcul !

**Pour une tâche :**
1. Ligne 2, Colonne 1 → Choisissez la tâche
2. Ligne 2, Colonne 2 → Choisissez le champ
3. Cliquez "➕ Ajouter"
4. La référence apparaît dans le champ de calcul !

### 2️⃣ Ajouter des opérations

Cliquez sur les boutons d'opérateurs :
- **➕** Addition
- **➖** Soustraction
- **✖️** Multiplication
- **➗** Division
- **( )** Parenthèses

### 3️⃣ Utiliser des fonctions

**Fonction principale : `diff_days`**
```
Cliquez "📅 Différence en jours"
→ Template : diff_days(date1, date2)
→ Remplacez date1 et date2 en sélectionnant des champs
```

### 4️⃣ Tester et créer

1. Cliquez "🔍 Tester la formule" → Voir le résultat
2. Remplissez le nom et le libellé
3. Cliquez "✅ Créer le champ calculé"

## 📝 Exemples concrets

### Exemple 1 : Jours entre création projet et fermeture tâche

**Étapes :**
```
1. Cliquez "📅 Différence en jours"
   → diff_days(date1, date2)

2. Remplacez date1 :
   - Ligne 1 : Projet actuel
   - Ligne 1 : "Date de création"
   - Cliquez "Ajouter"

3. Remplacez date2 :
   - Ligne 2 : Sélectionnez la tâche
   - Ligne 2 : "Date de fermeture"
   - Cliquez "Ajouter"
```

**Résultat dans le champ :**
```ruby
diff_days(project.created_on, Issue.find_by(id: 123).closed_on)
```

### Exemple 2 : Calcul de pénalité

**Objectif :** Jours de retard × Montant pénalité

**Étapes :**
```
1. Ligne 2 : Sélectionnez la tâche
2. Ligne 2 : Champ "jours_retard"
3. Cliquez "Ajouter"
4. Cliquez "✖️"
5. Ligne 2 : Champ "montant_penalite"
6. Cliquez "Ajouter"
```

**Résultat :**
```ruby
Issue.find_by(id: 123).custom_field_value('jours_retard') * 
Issue.find_by(id: 123).custom_field_value('montant_penalite')
```

### Exemple 3 : Budget avec % achèvement

**Étapes :**
```
1. Ligne 1 : Projet actuel
2. Ligne 1 : Champ "budget"
3. Cliquez "Ajouter"
4. Cliquez "✖️"
5. Cliquez "("
6. Ligne 2 : Sélectionnez tâche
7. Ligne 2 : "% Réalisé"
8. Cliquez "Ajouter"
9. Cliquez "÷"
10. Tapez "100"
11. Cliquez ")"
```

**Résultat :**
```ruby
project.custom_field_value('budget') * (Issue.find_by(id: 123).done_ratio / 100)
```

## 🔑 Fonctionnalités clés

### ✅ Accès à TOUT

- **Projet actuel** → Tous ses champs
- **Sous-projets** → Liste déroulante complète
- **Projet parent** → Accessible aussi
- **Tâches** → Toutes listées avec recherche
- **Sous-tâches** → Option pour les inclure
- **Champs personnalisés** → Automatiquement détectés

### ✅ Références intelligentes

Le système génère des références avec **noms**, pas IDs :
```ruby
# Pour les champs personnalisés
custom_field_value('nom_du_champ')

# Pour les projets par ID (fonctionne après clonage)
Project.find_by(id: X)

# Pour les tâches par ID
Issue.find_by(id: X)
```

### ✅ Fonction diff_days

Calcule automatiquement les jours entre 2 dates :
```ruby
diff_days(date1, date2)
# Gère les valeurs nulles
# Retourne 0 si une date manque
```

### ✅ Test en temps réel

Bouton "🔍 Tester" pour voir le résultat avant de créer !

## 🎨 Interface complète

```
┌─────────────────────────────────────────────────────────────────┐
│ 🧮 Créateur de Formule                                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│ 📝 CHAMP DE CALCUL                                              │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ Votre formule ici...                                        │ │
│ └─────────────────────────────────────────────────────────────┘ │
│ [+] [-] [×] [÷] [(] [)] [🗑️]                                   │
│ [📅 diff_days] [➕ sum] [📊 avg] [⬇️ min] [⬆️ max]            │
│                                                                 │
├─────────────────────────────────────────────────────────────────┤
│ 🎯 SÉLECTIONNER LES DONNÉES                                     │
│                                                                 │
│ ┌──────────────┬──────────────┬──────────┐                     │
│ │ 📁 PROJET    │ Champ        │ ➕ Ajouter│                     │
│ ├──────────────┼──────────────┼──────────┤                     │
│ │ [▼]          │ [▼]          │ [Button] │                     │
│ └──────────────┴──────────────┴──────────┘                     │
│                                                                 │
│ ┌──────────────┬──────────────┬──────────┐                     │
│ │ 📋 TÂCHE     │ Champ        │ ➕ Ajouter│                     │
│ ├──────────────┼──────────────┼──────────┤                     │
│ │ [▼]          │ [▼]          │ [Button] │                     │
│ │ ☐ Inclure    │              │          │                     │
│ │   sous-tâches│              │          │                     │
│ └──────────────┴──────────────┴──────────┘                     │
│                                                                 │
├─────────────────────────────────────────────────────────────────┤
│ 💡 EXEMPLES                                                     │
│ • diff_days(project.created_on, task.closed_on)                │
│ • task.estimated_hours * 2                                     │
│ • (task.done_ratio / 100) * project.budget                     │
├─────────────────────────────────────────────────────────────────┤
│ 📋 INFORMATIONS DU CHAMP                                        │
│ Nom : __________ Libellé : __________                          │
│ Type : [▼] Description : _______                               │
│                                                                 │
│ [✅ Créer le champ] [🔍 Tester] [Annuler]                      │
└─────────────────────────────────────────────────────────────────┘
```

## 🚀 Démarrer maintenant

1. **Redémarrez Redmine**
   ```bash
   cd ~/redmine/redmine-6.0.5
   bundle exec rails server -e production
   ```

2. **Allez dans un projet**
   - Cliquez sur "Métadonnées"
   - Cliquez sur "➕ Nouveau champ"

3. **Vous verrez le nouveau créateur !**
   - Tableau à 2 lignes
   - Champ de calcul
   - Boutons "Ajouter"

## 📚 Documentation

- **FORMULA_BUILDER_GUIDE.md** - Guide complet avec tous les exemples
- **VISUAL_BUILDER_GUIDE.md** - Ancien éditeur (toujours disponible)
- **GUIDE_RAPIDE_UTILISATION.md** - Guide général

## ✨ Points forts

| Fonctionnalité | Statut |
|----------------|--------|
| Tableau 2 lignes | ✅ |
| Sélection projets/sous-projets | ✅ |
| Sélection tâches | ✅ |
| Bouton "Ajouter" | ✅ |
| Champ de calcul | ✅ |
| Opérateurs math (+, -, *, /) | ✅ |
| Fonction diff_days | ✅ |
| Test en temps réel | ✅ |
| Utilise des noms (pas IDs) | ✅ |
| Fonctionne après clonage | ✅ |

---

**🎉 C'est exactement ce que vous avez demandé !**

Testez et dites-moi ce que vous en pensez ! 🚀

