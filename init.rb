require 'redmine'

Redmine::Plugin.register :redmine_project_meta do
  name 'Redmine Project Meta'
  author 'AOUAITI Ahmed'
  description 'Plugin pour gérer les métadonnées de projet avec calculs automatiques et génération de tâches'
  version '1.0.0'
  url 'https://github.com/aouaiti/redmine_project_meta'
  author_url 'https://github.com/aouaiti'

  requires_redmine version_or_higher: '6.0.0'

  settings default: {
    'enable_auto_task_spawn' => true,
    'enable_penalty_calculation' => true
  }, partial: 'settings/project_meta_settings'

  project_module :project_meta do
    permission :view_project_meta, {
      project_meta: [:index, :show]
    }
    permission :manage_project_meta, {
      project_meta: [:new, :create, :edit, :update, :destroy],
      project_meta_fields: [:index, :new, :create, :edit, :update, :destroy]
    }
  end

  menu :project_menu, :project_meta, { controller: 'project_meta', action: 'index' },
       caption: :label_project_meta, param: :project_id, after: :settings
end

Rails.application.config.after_initialize do
  require File.expand_path('../lib/redmine_project_meta', __FILE__)
end

