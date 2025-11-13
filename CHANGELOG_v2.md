# Changelog v2.0 - Éditeur Visuel

## 🎉 Nouveautés majeures

### ✅ Bug fixes

#### 1. Erreur HTTP 406 - CORRIGÉ
- Ajout de `respond_to` blocks dans tous les contrôleurs
- Compatibilité Rails 7.2 complète
- Formulaires avec `form_with` au lieu de `form_for`

#### 2. Erreur de recalcul - CORRIGÉ
- Gestion d'erreurs robuste dans `ProjectMetaCalculator`
- Protection contre les valeurs nulles
- Logs détaillés pour le debugging
- Méthodes `safe_*` pour tous les calculs

### 🎨 Interface utilisateur complètement repensée

#### 1. Éditeur visuel de formules
**Fichiers créés :**
- `app/controllers/project_meta_builder_controller.rb` - API pour l'éditeur
- `app/views/project_meta_fields/visual_builder.html.erb` - Interface visuelle

**Fonctionnalités :**
- ✅ Sélection visuelle des opérations (Somme, Moyenne, Compter, Min, Max)
- ✅ Affichage de TOUS les champs disponibles (standard + custom)
- ✅ Liste interactive des tâches et leurs champs
- ✅ Aperçu en temps réel du résultat
- ✅ Génération automatique de la formule Ruby
- ✅ Suggestions automatiques de noms et types
- ✅ Filtres pour affiner les calculs
- ✅ **Utilise des noms au lieu d'IDs** (fonctionne après clonage)

#### 2. Dashboard moderne
**Fichier :** `app/views/project_meta/index_improved.html.erb`

**Fonctionnalités :**
- ✅ Cards visuelles avec gradients colorés
- ✅ Compteurs géants pour les métriques clés
- ✅ Animations au survol
- ✅ Design responsive
- ✅ Icônes emoji pour la lisibilité
- ✅ Guide rapide intégré

#### 3. Templates en 1 clic
**Fichier :** `app/views/project_meta_fields/new_simple.html.erb`

**Templates disponibles :**
- ⏰ Nombre de tâches en retard
- 📅 Total des jours de retard
- ✅ Taux d'achèvement
- ⚙️ Champ personnalisé

## 🔧 Améliorations techniques

### Utilisation de noms au lieu d'IDs

**Avant (avec IDs) :**
```ruby
custom_value_for(123) # ❌ Ne fonctionne pas après clonage
```

**Maintenant (avec noms) :**
```ruby
custom_field_value('budget') # ✅ Fonctionne toujours
```

### API REST pour l'éditeur

**Nouveaux endpoints :**
- `GET /projects/:id/meta_builder/tasks` - Liste des tâches et leurs champs
- `GET /projects/:id/meta_builder/project_fields` - Champs du projet
- `GET /projects/:id/meta_builder/generate_formula` - Génération de formule

### Génération intelligente de formules

L'éditeur génère automatiquement du code Ruby optimisé :

```ruby
# Pour une somme
issues.sum { |i| (i.estimated_hours || 0).to_f }

# Pour une moyenne avec filtre
filtered = issues.where(status: IssueStatus.where(is_closed: true))
count = filtered.count
count > 0 ? filtered.sum { |i| i.done_ratio.to_f } / count : 0

# Pour un comptage avec condition
issues.select { |i| i.calculate_delay_days > 0 }.count
```

## 📚 Documentation

### Nouveaux fichiers de documentation

1. **VISUAL_BUILDER_GUIDE.md** - Guide complet de l'éditeur visuel
   - Exemples pratiques
   - Cas d'usage avancés
   - Dépannage

2. **GUIDE_RAPIDE_UTILISATION.md** - Guide de démarrage rapide
   - Installation
   - Premiers pas
   - Astuces

3. **CHANGELOG_v2.md** - Ce fichier
   - Liste des changements
   - Améliorations techniques

## 🎯 Comparaison Avant/Après

### Création d'un champ

| Avant | Après |
|-------|-------|
| Remplir 8 champs dans un formulaire | 4 clics dans l'interface |
| Écrire du code Ruby | Sélection visuelle |
| Chercher les noms de champs | Tous affichés automatiquement |
| Risque d'erreurs de syntaxe | Formule générée automatiquement |
| Pas d'aperçu | Résultat instantané |
| Erreur HTTP 406 | ✅ Fonctionne parfaitement |

### Interface

| Avant | Après |
|-------|-------|
| Liste basique | Dashboard avec cards colorées |
| Texte brut | Compteurs géants visuels |
| Pas d'animations | Animations fluides |
| Pas de guide | Guide intégré dans l'interface |

## 🚀 Migration des utilisateurs existants

**Bonne nouvelle :** Vos champs existants continuent de fonctionner !

- Les formules Ruby existantes sont préservées
- Vous pouvez migrer progressivement vers l'éditeur visuel
- Les deux modes coexistent

## 🔮 Roadmap future

### Priorités à court terme
- [ ] Éditeur de formules pour les calculs complexes (date, texte)
- [ ] Export/Import de configurations de champs
- [ ] Graphiques pour visualiser l'évolution
- [ ] Notifications basées sur les seuils

### Idées à long terme
- [ ] Éditeur drag & drop complet
- [ ] Bibliothèque de formules partagées
- [ ] IA pour suggérer des formules
- [ ] API REST complète

## 📊 Statistiques

- **Lignes de code ajoutées** : ~2000
- **Fichiers créés** : 7
- **Fichiers modifiés** : 12
- **Bugs corrigés** : 2 majeurs
- **Documentation** : 3 guides complets

## 🙏 Remerciements

Merci à l'utilisateur pour ses retours détaillés qui ont permis de créer cette version 2.0 !

---

**Version** : 2.0.0  
**Date** : 2025-10-17  
**Compatibilité** : Redmine 6.0.5+, Rails 7.2+, Ruby 3.1+

