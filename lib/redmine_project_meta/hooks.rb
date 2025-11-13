module RedmineProjectMeta
  class Hooks < Redmine::Hook::ViewListener
    def view_projects_show_left(context = {})
      project = context[:project]
      return '' unless project.module_enabled?(:project_meta)

      controller = context[:controller]
      controller.send(:render_to_string, {
        partial: 'project_meta/project_meta_summary',
        locals: { project: project }
      })
    end

    def controller_issues_edit_after_save(context = {})
      issue = context[:issue]
      project = issue.project
      return unless project.module_enabled?(:project_meta)

      # Recalculer les métadonnées du projet après la modification d'une tâche
      ProjectMetaCalculator.calculate_for_project(project)

      # Vérifier si des tâches doivent être générées
      if Setting.plugin_redmine_project_meta['enable_auto_task_spawn']
        RedmineProjectMeta::TaskSpawner.new(project, issue).spawn_tasks
      end
    end
  end
end

