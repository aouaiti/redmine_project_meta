module RedmineProjectMeta
  class TaskSpawner
    attr_reader :project, :trigger_issue

    def initialize(project, trigger_issue = nil)
      @project = project
      @trigger_issue = trigger_issue
    end

    def spawn_tasks
      project.spawned_task_rules.active.each do |rule|
        next unless should_spawn?(rule)

        create_task_from_rule(rule)
      end
    end

    private

    def should_spawn?(rule)
      return false if rule.condition.blank?

      begin
        RedmineProjectMeta::FormulaEvaluator.new(project, rule.condition).evaluate
      rescue => e
        Rails.logger.error "Erreur d'évaluation de condition: #{e.message}"
        false
      end
    end

    def create_task_from_rule(rule)
      # Vérifier si une tâche similaire existe déjà
      existing = project.issues.find_by(
        subject: interpolate_string(rule.task_subject),
        tracker_id: rule.tracker_id
      )

      return if existing && !rule.allow_duplicates

      issue = Issue.new(
        project: project,
        subject: interpolate_string(rule.task_subject),
        description: interpolate_string(rule.task_description),
        tracker_id: rule.tracker_id || project.trackers.first&.id,
        author_id: User.current.id,
        priority_id: rule.priority_id || IssuePriority.default.id,
        status_id: IssueStatus.default.id
      )

      # Appliquer les champs personnalisés de la règle
      if rule.custom_field_values.present?
        rule.custom_field_values.each do |field_id, value|
          issue.custom_field_values = { field_id => interpolate_string(value) }
        end
      end

      if issue.save
        Rails.logger.info "Tâche générée: #{issue.subject} (ID: #{issue.id})"
      else
        Rails.logger.error "Erreur lors de la création de la tâche: #{issue.errors.full_messages.join(', ')}"
      end
    end

    def interpolate_string(str)
      return str if str.blank?

      # Remplacer les variables dans la chaîne
      # Exemple: "Pénalité pour retard: {total_penalty}"
      str.gsub(/\{([^}]+)\}/) do |match|
        field_name = $1
        project.meta_field_value(field_name) || match
      end
    end
  end
end

