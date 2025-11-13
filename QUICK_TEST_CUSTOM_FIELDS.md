# ⚡ Test Rapide - Champs Personnalisés

## 🚀 Test en 3 minutes

### Étape 1 : Redémarrer le serveur (IMPORTANT !)
```bash
cd ~/redmine/redmine-6.0.5

# Arrêter le serveur (Ctrl+C si lancé)
# Puis relancer :
bundle exec rails server -e production
```

⚠️ **Sans redémarrage, les corrections ne seront PAS actives !**

---

### Étape 2 : Créer un champ personnalisé test (si vous n'en avez pas)

1. **Administration** → **Champs personnalisés** → **Demandes**
2. **Nouveau champ personnalisé**
3. Remplir :
   - Nom : `Test Budget`
   - Format : `Décimal`
   - Cocher tous les trackers
4. **Créer**

---

### Étape 3 : Ajouter une valeur au champ

1. Ouvrir **n'importe quelle tâche** de votre projet
2. Trouver le champ **Test Budget**
3. Entrer : `1234.56`
4. **Sauvegarder**

---

### Étape 4 : Tester avec le plugin

1. **Projet** → **Métadonnées** → **➕ Nouveau champ**

2. **Sélectionner** :
   - Tâche : La tâche que vous venez de modifier
   - Champ personnalisé : `Test Budget`

3. **Cliquer** : ➕ Ajouter

4. La formule devrait ressembler à :
```ruby
Issue.find_by(id: 123).custom_field_value('Test Budget')
```

5. **Cliquer** : 🔍 Tester la formule

---

### ✅ Résultat attendu

- **AVANT la correction** : ❌ Affichait `null`
- **APRÈS la correction** : ✅ Affiche `1234.56`

---

### 🔥 Test bonus : Somme de tous les budgets

Si vous avez plusieurs tâches avec le champ `Test Budget` :

**Formule** :
```ruby
issues.sum { |i| (i.custom_field_value('Test Budget') || 0).to_f }
```

**Tester** → Devrait afficher la somme totale (ex: `12345.67`)

---

## 🐛 Si ça ne marche toujours pas

### 1. Vérifier le nom exact du champ
Le nom doit être **EXACTEMENT** le même (majuscules/minuscules)

Dans la console Rails :
```bash
cd ~/redmine/redmine-6.0.5
bundle exec rails console production

# Puis :
Issue.first.custom_field_values.each { |cfv| puts cfv.custom_field.name }
```

### 2. Vérifier que le serveur a redémarré
```bash
ps aux | grep rails
```

Si vous voyez un processus, tuez-le et relancez.

### 3. Vérifier les logs
```bash
tail -n 50 ~/redmine/redmine-6.0.5/log/production.log
```

---

## 🎯 Cas d'usage courants

### Budget total
```ruby
issues.sum { |i| (i.custom_field_value('Budget') || 0).to_f }
```

### Nombre de tâches avec un flag
```ruby
issues.count { |i| i.custom_field_value('Urgent') == '1' }
```

### Valeur moyenne
```ruby
values = issues.map { |i| (i.custom_field_value('Note') || 0).to_f }.reject(&:zero?)
values.any? ? values.sum / values.size : 0
```

---

## ✨ C'est corrigé !

Si le test affiche `1234.56` au lieu de `null`, **c'est bon** ! 🎉

Vous pouvez maintenant utiliser tous vos champs personnalisés dans vos formules.

