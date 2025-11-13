module RedmineProjectMeta
  module IssuePatch
    def self.included(base)
      base.class_eval do
        after_save :update_project_meta
        after_destroy :update_project_meta
      end
    end

    def update_project_meta
      return unless project.module_enabled?(:project_meta)

      # Recalculer les métadonnées du projet
      ProjectMetaCalculator.calculate_for_project(project)
    end

    # Méthode helper pour obtenir la valeur d'un champ personnalisé
    def custom_field_value(field_name)
      # Méthode 1: Chercher le CustomField par nom
      custom_field = available_custom_fields.detect { |cf| cf.name == field_name }
      
      # Si le champ n'existe pas ou n'est pas disponible pour cette issue
      return nil unless custom_field
      
      # Méthode 2: Utiliser l'API Redmine native custom_value_for
      custom_value = custom_value_for(custom_field)
      
      # Retourner la valeur (peut être nil si non définie)
      custom_value&.value
    rescue => e
      Rails.logger.error "Erreur lors de l'accès au champ personnalisé '#{field_name}': #{e.message}"
      nil
    end

    # Calculer les jours de retard
    def calculate_delay_days
      return 0 unless due_date && closed_on

      resolution_date = closed_on.to_date
      start = due_date

      (resolution_date - start).to_i
    end

    # Calculer la pénalité de retard
    def calculate_penalty(penalty_amount)
      delay = calculate_delay_days
      delay > 0 ? delay * penalty_amount.to_f : 0
    end
  end
end

unless Issue.included_modules.include?(RedmineProjectMeta::IssuePatch)
  Issue.send(:include, RedmineProjectMeta::IssuePatch)
end

