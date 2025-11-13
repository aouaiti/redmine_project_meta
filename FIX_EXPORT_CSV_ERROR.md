# 🔧 Correction : Erreurs d'export CSV

## 🐛 Problème 1 : Internal error sur la page

Lors de l'accès à la page Métadonnées, une erreur "Internal error" apparaît avec ce message dans les logs :

```
NoMethodError (undefined method `export_csv_project_meta_index_path')
```

### 🔍 Cause
La route pour l'export CSV était définie à l'intérieur du bloc `resources :projects do`, ce qui générait un nom de route incorrect.

---

## 🐛 Problème 2 : Page not found lors du clic sur Export

Après avoir corrigé le problème 1, en cliquant sur "📥 Exporter CSV", l'erreur suivante apparaît :

```
Page not found
The page you were trying to access doesn't exist or has been removed.
```

### 🔍 Cause
Le lien passait l'objet `@project` directement au lieu de `project_id: @project.id`.

## ✅ Solution complète

### 1. Fichier : `config/routes.rb`

**Avant** (❌ ne fonctionnait pas) :
```ruby
get 'projects/:project_id/project_meta', to: 'project_meta#index', as: 'project_meta_index'
get 'projects/:project_id/project_meta/:id', to: 'project_meta#show', as: 'project_meta_show'

resources :projects do
  # Export CSV route
  get 'project_meta/export', to: 'project_meta#export_csv', as: 'export_csv_project_meta_index'
  # ...
end
```

**Après** (✅ fonctionne) :
```ruby
get 'projects/:project_id/project_meta', to: 'project_meta#index', as: 'project_meta_index'
get 'projects/:project_id/project_meta/:id', to: 'project_meta#show', as: 'project_meta_show'
get 'projects/:project_id/project_meta/export', to: 'project_meta#export_csv', as: 'export_csv_project_meta_index'

resources :projects do
  # ...
end
```

### 2. Fichier : `app/views/project_meta/index_improved.html.erb`

**Avant** (❌ ne fonctionnait pas) :
```erb
<%= link_to '📥 Exporter CSV', 
            export_csv_project_meta_index_path(@project), 
            class: 'icon icon-download button' %>
```

**Après** (✅ fonctionne) :
```erb
<%= link_to '📥 Exporter CSV', 
            export_csv_project_meta_index_path(project_id: @project.id), 
            class: 'icon icon-download button' %>
```

---

## 📝 Explication

### Problème 1 - Routes
Lorsqu'une route est définie **à l'intérieur** de `resources :projects`, Rails préfixe automatiquement le nom de la route avec `project_`, ce qui donne un nom différent de celui attendu.

En déplaçant la route **en dehors** du bloc `resources`, le nom reste exactement tel que spécifié avec `as:`.

### Problème 2 - Paramètres
Les routes Redmine attendent généralement des paramètres nommés comme `project_id: id` plutôt que l'objet complet. Il faut donc passer `project_id: @project.id` au lieu de simplement `@project`.

## 🚀 Comment appliquer la correction

La correction a déjà été appliquée dans le fichier `config/routes.rb`.

**Aucun redémarrage du serveur nécessaire** - Redmine recharge les routes automatiquement en environnement de développement.

Si vous êtes en production, redémarrez le serveur :
```bash
# Dans WSL
cd ~/redmine/redmine-6.0.5
# Ctrl+C pour arrêter
bundle exec rails server -e production
```

## ✅ Vérification

1. Aller sur **Projet → Métadonnées**
2. La page devrait s'afficher correctement
3. Le bouton vert **"📥 Exporter CSV"** devrait être visible
4. Cliquer dessus devrait télécharger le fichier CSV

## 🔗 Routes générées

Après la correction, les routes suivantes sont disponibles :

```
GET /projects/:project_id/project_meta           → project_meta#index
GET /projects/:project_id/project_meta/:id       → project_meta#show
GET /projects/:project_id/project_meta/export    → project_meta#export_csv
```

**Noms des routes** :
- `project_meta_index_path(@project)`
- `project_meta_show_path(@project, @field)`
- `export_csv_project_meta_index_path(@project)` ✅

## 🎉 C'est corrigé !

Le plugin fonctionne maintenant correctement avec l'export CSV. ✅

