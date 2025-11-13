module RedmineProjectMeta
  module ProjectCopyPatch
    def self.included(base)
      base.class_eval do
        after_save :copy_meta_fields_from_source, if: :copy_from_project?
      end
    end

    private

    def copy_from_project?
      @copied_from.present?
    end

    def copy_meta_fields_from_source
      return unless @copied_from
      
      source_project = Project.find_by(id: @copied_from)
      return unless source_project
      
      # Copier tous les champs de métadonnées
      source_project.project_meta_fields.each do |source_field|
        new_field = project_meta_fields.create(
          name: source_field.name,
          label: source_field.label,
          field_type: source_field.field_type,
          formula: source_field.formula,
          description: source_field.description,
          is_calculated: source_field.is_calculated,
          is_visible: source_field.is_visible,
          position: source_field.position
        )
        
        Rails.logger.info "Copié le champ méta '#{source_field.name}' vers le projet #{identifier}"
      end
      
      # Copier les règles de génération de tâches
      source_project.spawned_task_rules.each do |source_rule|
        spawned_task_rules.create(
          name: source_rule.name,
          description: source_rule.description,
          condition: source_rule.condition,
          task_subject: source_rule.task_subject,
          task_description: source_rule.task_description,
          tracker_id: source_rule.tracker_id,
          priority_id: source_rule.priority_id,
          is_active: source_rule.is_active,
          allow_duplicates: source_rule.allow_duplicates,
          custom_field_values: source_rule.custom_field_values
        )
      end
      
      Rails.logger.info "Métadonnées copiées du projet #{source_project.identifier} vers #{identifier}"
    end
  end
end

unless Project.included_modules.include?(RedmineProjectMeta::ProjectCopyPatch)
  Project.send(:include, RedmineProjectMeta::ProjectCopyPatch)
end

