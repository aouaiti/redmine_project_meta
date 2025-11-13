# 🧪 Guide de Test - Version 3.0

## Avant de tester

1. **Redémarrer le serveur Redmine** :
```bash
bundle exec rails server -e production
```

2. **Vérifier que le module est activé** :
   - Aller dans : Projet → Paramètres → Modules
   - Cocher "Métadonnées de projet"
   - Sauvegarder

---

## 🎯 Tests à effectuer

### Test 1 : Créer un champ calculé simple

1. **Aller sur** : Projet → Métadonnées
2. **Cliquer** : ➕ Nouveau champ
3. **Sélectionner** :
   - Projet : Projet actuel
   - Champ : "Nombre de tâches" (ou similaire)
4. **Cliquer** : ➕ Ajouter
5. **La formule devrait apparaître** dans le champ de texte
6. **Cliquer** : 🔍 Tester la formule
7. **Vérifier** : Un résultat s'affiche en vert avec ✅

**Résultat attendu** :
- ✅ Le résultat s'affiche immédiatement
- ✅ Le fond devient vert
- ✅ Le nombre affiché correspond au nombre réel de tâches

---

### Test 2 : Créer un champ avec diff_days

1. **Nouveau champ**
2. **Sélectionner** :
   - Tâche : Une tâche du projet
   - Champ : "Date de début"
3. **Ajouter** et **noter la référence** (ex: `issues.find_by(subject: "Ma tâche").start_date`)
4. **Répéter** pour la date de fin
5. **Dans le champ formule, taper** :
```ruby
diff_days(issues.first.start_date, issues.first.due_date)
```
6. **Tester** : Devrait afficher le nombre de jours

**Résultat attendu** :
- ✅ Calcul de différence en jours fonctionne
- ✅ Affichage du résultat correct

---

### Test 3 : Sauvegarder un champ

1. **Créer un champ** avec formule valide
2. **Remplir** :
   - Nom : `test_retards`
   - Label : `Nombre de retards`
   - Description : `Compte les tâches en retard`
3. **Cliquer** : ✅ Créer le champ calculé

**Résultat attendu** :
- ✅ Redirection vers la page d'index
- ✅ Message de succès s'affiche
- ✅ Le champ apparaît dans la liste
- ✅ **LA VALEUR EST AFFICHÉE** dans la carte colorée

---

### Test 4 : Vérifier l'affichage sur l'aperçu du projet

1. **Aller** : Projet → Aperçu
2. **Scroller vers le bas** : Chercher la boîte "📊 Métadonnées du projet"

**Résultat attendu** :
- ✅ Boîte des métadonnées visible
- ✅ Tous les champs calculés affichés
- ✅ Valeurs en gras et en couleur bleue
- ✅ Lien "🔍 Voir les détails" présent

---

### Test 5 : Recalculer

1. **Sur** : Projet → Métadonnées
2. **Cliquer** : 🔄 Recalculer
3. **Vérifier** : Message de succès

**Résultat attendu** :
- ✅ Pas d'erreur "Internal error"
- ✅ Message de succès
- ✅ Valeurs mises à jour

---

## ❌ Ce qui ne devrait PLUS apparaître

### Sur la page Métadonnées :
- ❌ **PAS de carte "Retards"** hardcodée
- ❌ **PAS de carte "Jours de retard"** hardcodée
- ❌ **PAS de carte "Achèvement"** hardcodée
- ❌ **PAS de carte "Pénalités"** hardcodée

**Seulement** : Les cartes des champs que VOUS avez créés

### Sur la page Aperçu :
- ❌ **PAS de valeurs hardcodées** (total_retards, penalites_totales, etc.)

**Seulement** : Les champs que VOUS avez créés

---

## 🐛 Problèmes potentiels et solutions

### Problème : "Internal error" en cliquant Nouveau champ
**Solution** : Vérifier les logs :
```bash
tail -n 50 ~/redmine/redmine-6.0.5/log/production.log
```

### Problème : Valeurs ne s'affichent pas après création
**Solution** :
1. Vérifier que le champ est marqué "Calculé" ✅
2. Cliquer sur "🔄 Recalculer"
3. Vérifier les logs pour erreurs de formule

### Problème : Bouton "Tester" ne montre rien
**Solution** :
1. Ouvrir la console navigateur (F12)
2. Vérifier les erreurs JavaScript
3. Vérifier que la formule n'est pas vide

### Problème : Rien n'apparaît sur la page Aperçu
**Solution** :
1. Vérifier que les champs ont `is_visible: true`
2. Vérifier qu'au moins un champ existe
3. Vérifier que le module est activé dans le projet

---

## 📸 Captures d'écran attendues

### Page Métadonnées (index)
```
┌─────────────────────────────────────────┐
│  [➕ Nouveau champ]  [🔄 Recalculer]    │
└─────────────────────────────────────────┘

📊 Métadonnées du projet : Mon Projet

┌────────────┐ ┌────────────┐ ┌────────────┐
│ Champ 1    │ │ Champ 2    │ │ Champ 3    │
│            │ │            │ │            │
│    42      │ │    156     │ │   98.5%    │
│ Description│ │ Description│ │ Description│
└────────────┘ └────────────┘ └────────────┘
       (Dégradés de couleurs différents)
```

### Page Aperçu (Overview)
```
📊 Métadonnées du projet
┌──────────────────────────────────┐
│ Champ 1             │    42      │
│ Champ 2             │   156      │
│ Champ 3             │  98.5%     │
└──────────────────────────────────┘
[🔍 Voir les détails]
```

### Formulaire avec résultat de test
```
📝 Champ de calcul
┌────────────────────────────────────┐
│ issues.count                       │
└────────────────────────────────────┘

🔍 Tester la formule

┌────────────────────────────────────┐
│ ✅ Résultat: 42                    │  ← FOND VERT
└────────────────────────────────────┘
```

---

## ✅ Checklist finale

Avant de considérer le test comme réussi, vérifier :

- [ ] Création de champ fonctionne
- [ ] Test de formule affiche résultat
- [ ] Sauvegarde de champ fonctionne
- [ ] Valeur affichée sur page Métadonnées
- [ ] Valeur affichée sur page Aperçu
- [ ] Recalculer fonctionne sans erreur
- [ ] AUCUNE carte hardcodée visible
- [ ] AUCUNE valeur hardcodée visible
- [ ] Boutons bien alignés et lisibles
- [ ] Tableaux de sélection bien dimensionnés

---

**Si tous les tests passent : 🎉 Le plugin est prêt !**

**Si des tests échouent : 📝 Noter les erreurs et consulter les logs**

