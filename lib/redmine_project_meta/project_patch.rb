module RedmineProjectMeta
  module ProjectPatch
    def self.included(base)
      base.class_eval do
        has_many :project_meta_fields, dependent: :destroy
        has_many :project_meta_values, dependent: :destroy
        has_many :spawned_task_rules, dependent: :destroy
      end
    end

    def meta_field_value(field_name)
      value = project_meta_values.find_by(field_name: field_name)
      value&.value
    end

    def set_meta_field_value(field_name, value)
      meta_value = project_meta_values.find_or_initialize_by(field_name: field_name)
      meta_value.value = value
      meta_value.save
    end

    # Méthode helper pour obtenir la valeur d'un champ personnalisé du projet
    def custom_field_value(field_name)
      # Méthode 1: Chercher le CustomField par nom parmi les champs disponibles pour les projets
      custom_field = ProjectCustomField.where(name: field_name).first
      
      # Si le champ n'existe pas
      return nil unless custom_field
      
      # Méthode 2: Utiliser l'API Redmine native custom_value_for
      custom_value = custom_value_for(custom_field)
      
      # Retourner la valeur (peut être nil si non définie)
      custom_value&.value
    rescue => e
      Rails.logger.error "Erreur lors de l'accès au champ personnalisé de projet '#{field_name}': #{e.message}"
      nil
    end

    def calculate_meta_fields
      project_meta_fields.where(is_calculated: true).each do |field|
        begin
          result = RedmineProjectMeta::FormulaEvaluator.new(self, field.formula).evaluate
          set_meta_field_value(field.name, result)
        rescue => e
          Rails.logger.error "Erreur lors du calcul du champ #{field.name}: #{e.message}"
        end
      end
    end
  end
end

unless Project.included_modules.include?(RedmineProjectMeta::ProjectPatch)
  Project.send(:include, RedmineProjectMeta::ProjectPatch)
end

