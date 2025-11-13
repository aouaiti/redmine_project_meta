# Installation - Redmine Project Meta

## Prérequis

- Redmine 6.0.0 ou supérieur
- Ruby 2.7 ou supérieur
- Rails 6.1 ou supérieur

## Installation

### Étape 1 : Copier le plugin

Copiez le dossier du plugin dans le répertoire `plugins` de votre installation Redmine :

```bash
cd /chemin/vers/redmine
cp -r /chemin/vers/redmine_project_meta plugins/
```

Ou clonez depuis Git :

```bash
cd /chemin/vers/redmine/plugins
git clone [url] redmine_project_meta
```

### Étape 2 : Installer les dépendances

```bash
cd /chemin/vers/redmine
bundle install --without development test
```

### Étape 3 : Exécuter les migrations

```bash
RAILS_ENV=production rake redmine:plugins:migrate NAME=redmine_project_meta
```

### Étape 4 : Redémarrer Redmine

Selon votre configuration :

**Pour Passenger :**
```bash
touch tmp/restart.txt
```

**Pour Puma :**
```bash
sudo systemctl restart redmine
```

**Pour WEBrick (développement) :**
```bash
rails server -e production
```

### Étape 5 : Activer le module dans vos projets

1. Connectez-vous à Redmine en tant qu'administrateur
2. Allez dans un projet
3. Cliquez sur **Paramètres** > **Modules**
4. Cochez **Métadonnées du projet**
5. Cliquez sur **Enregistrer**

### Étape 6 : Configuration (optionnel)

1. Allez dans **Administration** > **Plugins**
2. Trouvez **Redmine Project Meta**
3. Cliquez sur **Configurer**
4. Ajustez les paramètres selon vos besoins
5. Cliquez sur **Appliquer**

## Vérification de l'installation

1. Allez dans un projet où le module est activé
2. Vous devriez voir un nouvel élément de menu **Métadonnées**
3. Cliquez dessus pour accéder à la gestion des métadonnées

## Désinstallation

### Étape 1 : Annuler les migrations

```bash
RAILS_ENV=production rake redmine:plugins:migrate NAME=redmine_project_meta VERSION=0
```

### Étape 2 : Supprimer le plugin

```bash
cd /chemin/vers/redmine/plugins
rm -rf redmine_project_meta
```

### Étape 3 : Redémarrer Redmine

```bash
touch tmp/restart.txt
```

## Mise à jour

1. Sauvegardez votre base de données
2. Remplacez les fichiers du plugin par la nouvelle version
3. Exécutez les migrations :
   ```bash
   RAILS_ENV=production rake redmine:plugins:migrate NAME=redmine_project_meta
   ```
4. Redémarrez Redmine

## Dépannage

### Le plugin n'apparaît pas dans la liste des plugins

- Vérifiez que le dossier du plugin est dans `plugins/`
- Vérifiez les permissions des fichiers
- Consultez les logs : `log/production.log`

### Erreur lors des migrations

- Vérifiez que votre base de données est accessible
- Vérifiez que vous avez les permissions nécessaires
- Consultez les logs pour plus de détails

### Le module n'apparaît pas dans les paramètres du projet

- Redémarrez Redmine
- Vérifiez que le plugin est bien listé dans **Administration** > **Plugins**
- Videz le cache de Redmine :
  ```bash
  RAILS_ENV=production rake tmp:cache:clear
  ```

## Support

Pour obtenir de l'aide :
- Consultez la documentation : `doc/USAGE_FR.md`
- Ouvrez un ticket sur GitHub
- Consultez les forums Redmine

## Logs

Les logs du plugin sont écrits dans `log/production.log`. En cas de problème, consultez ce fichier pour plus d'informations.

```bash
tail -f log/production.log
```

