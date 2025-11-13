# 📥 Guide Export CSV

## 🎯 Exporter vos métadonnées au format CSV

Le plugin permet d'exporter toutes vos métadonnées de projet au format CSV pour les analyser dans Excel, LibreOffice ou tout autre outil.

---

## 🚀 Comment exporter ?

### Méthode simple

1. **Aller sur** : Projet → Métadonnées
2. **Cliquer** : Bouton vert **"📥 Exporter CSV"** en haut à droite
3. **Télécharger** : Le fichier CSV se télécharge automatiquement

**Nom du fichier** : `metadonnees_[identifiant_projet]_[date].csv`

**Exemple** : `metadonnees_mon-projet_2024-10-17.csv`

---

## 📊 Contenu du fichier CSV

Le fichier CSV contient deux sections :

### Section 1 : Tous vos champs de métadonnées

| Colonne | Description |
|---------|-------------|
| **Nom du champ** | Nom technique du champ (ex: `budget_total`) |
| **Label** | Nom affiché (ex: `Budget Total`) |
| **Type** | Type de données (string, float, integer, date) |
| **Valeur actuelle** | La valeur calculée actuelle |
| **Calculé** | Oui/Non - Est-ce un champ calculé ? |
| **Description** | Description du champ |
| **Formule** | La formule utilisée (si calculé) |

### Section 2 : Informations du projet

- Nom du projet
- Identifiant du projet
- Date et heure de l'export
- Nombre total de champs
- Nombre total de tâches

---

## 📋 Exemple de fichier CSV

```csv
Nom du champ;Label;Type;Valeur actuelle;Calculé;Description;Formule
budget_total;Budget Total;float;15000.0;Oui;Somme de tous les budgets;issues.sum { |i| (i.custom_field_value('Budget') || 0).to_f }
budget_moyen;Budget Moyen;float;5000.0;Oui;Budget moyen par tâche;budgets = issues.map { |i| (i.custom_field_value('Budget') || 0).to_f }.reject(&:zero?); budgets.any? ? budgets.sum / budgets.size.to_f : 0
nombre_taches;Nombre de Tâches;integer;42;Oui;Nombre total de tâches;issues.count
taux_achevement;Taux d'Achèvement;float;75.5;Oui;Pourcentage de tâches terminées;(issues.where(status: IssueStatus.where(is_closed: true)).count.to_f / issues.count * 100).round(2)

Informations du projet
Nom;Mon Super Projet
Identifiant;mon-projet
Date d'export;2024-10-17 14:30:45
Nombre de champs;4
Nombre de tâches;42
```

---

## 💡 Utilisation du CSV

### Dans Excel / LibreOffice Calc

1. **Ouvrir Excel**
2. **Fichier → Ouvrir**
3. **Sélectionner** : Le fichier CSV
4. **Important** : Choisir le séparateur **`;`** (point-virgule)
5. **Encodage** : UTF-8

Les données s'afficheront dans un tableau bien formaté !

---

### Analyser les données

Une fois dans Excel, vous pouvez :

- ✅ Créer des graphiques
- ✅ Filtrer les champs calculés
- ✅ Comparer les valeurs
- ✅ Partager avec votre équipe
- ✅ Archiver les données historiques

---

## 🔄 Export régulier

### Cas d'usage courants :

1. **Suivi hebdomadaire** : Exporter chaque semaine pour suivre l'évolution
2. **Rapports mensuels** : Créer des rapports de fin de mois
3. **Audit** : Garder une trace des valeurs à un instant T
4. **Comparaison** : Comparer plusieurs projets côte à côte

### Astuce : Automatisation

Vous pouvez créer un script pour télécharger automatiquement le CSV :

```bash
# Linux/Mac/WSL
curl -u username:password "https://redmine.example.com/projects/mon-projet/project_meta/export" -o export_$(date +%Y%m%d).csv
```

---

## 📊 Format du CSV

### Séparateur
Le fichier utilise le **point-virgule** (`;`) comme séparateur, compatible avec Excel français.

### Encodage
Le fichier est encodé en **UTF-8** pour supporter les caractères accentués.

### En-têtes
La première ligne contient les noms des colonnes.

---

## 🔧 Personnalisation

Si vous voulez modifier le format d'export, éditez le fichier :

```
app/controllers/project_meta_controller.rb
```

Méthode `generate_csv` :

```ruby
def generate_csv
  require 'csv'
  
  CSV.generate(headers: true, col_sep: ';', encoding: 'UTF-8') do |csv|
    # Personnalisez ici
    csv << ['Colonne1', 'Colonne2', 'Colonne3']
    # ...
  end
end
```

**Paramètres modifiables** :
- `col_sep: ';'` → Séparateur (virgule, point-virgule, tabulation)
- `encoding: 'UTF-8'` → Encodage
- `headers: true` → Inclure ou non les en-têtes

---

## 🎯 Exemples d'utilisation

### Exemple 1 : Rapport mensuel

1. Export le 1er de chaque mois
2. Ouverture dans Excel
3. Création de graphiques d'évolution
4. Envoi au management

---

### Exemple 2 : Comparaison de projets

1. Exporter les métadonnées de chaque projet
2. Regrouper dans un fichier Excel maître
3. Créer des tableaux croisés dynamiques
4. Identifier les projets à risque

---

### Exemple 3 : Documentation

1. Export régulier des formules utilisées
2. Documentation des champs calculés
3. Partage avec les nouveaux membres de l'équipe
4. Archivage pour référence future

---

## 📌 Points importants

### Ce qui est exporté
- ✅ Tous les champs de métadonnées (calculés et manuels)
- ✅ Les valeurs actuelles
- ✅ Les formules complètes
- ✅ Les descriptions
- ✅ Les informations du projet

### Ce qui N'est PAS exporté
- ❌ L'historique des valeurs
- ❌ Les tâches individuelles
- ❌ Les champs personnalisés Redmine standards
- ❌ Les pièces jointes

---

## 🔍 Dépannage

### Le CSV ne s'ouvre pas correctement dans Excel

**Solution 1** : Changer le séparateur
- Excel → Options → Avancé
- Séparateur de liste : Choisir `;`

**Solution 2** : Importer manuellement
- Excel → Données → Depuis un fichier texte/CSV
- Choisir séparateur `;`
- Choisir encodage UTF-8

---

### Les accents sont mal affichés

**Solution** : Vérifier l'encodage lors de l'import
- Toujours choisir **UTF-8**
- Ne pas choisir ANSI ou Windows-1252

---

### Le fichier est vide

**Vérifications** :
1. Le projet a-t-il des champs de métadonnées ?
2. Avez-vous les permissions pour voir les métadonnées ?
3. Vérifiez les logs du serveur

```bash
tail -f ~/redmine/redmine-6.0.5/log/production.log
```

---

## ✨ Fonctionnalités futures possibles

- 📊 Export au format Excel natif (.xlsx)
- 📈 Export avec graphiques intégrés
- 📅 Export de l'historique des valeurs
- 🔄 Export automatique programmé
- 📧 Envoi par email automatique

---

## 🎉 C'est tout !

Vous savez maintenant comment :
- ✅ Exporter vos métadonnées en CSV
- ✅ Ouvrir le fichier dans Excel
- ✅ Analyser vos données
- ✅ Créer des rapports

**Profitez-en pour suivre vos projets efficacement ! 📊**

