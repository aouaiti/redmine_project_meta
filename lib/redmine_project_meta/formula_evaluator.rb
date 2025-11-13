module RedmineProjectMeta
  class FormulaEvaluator
    attr_reader :project, :formula

    def initialize(project, formula)
      @project = project
      @formula = formula
    end

    def evaluate
      # Créer un contexte sécurisé pour l'évaluation
      binding_context = create_binding_context

      # Évaluer la formule dans le contexte
      eval(formula, binding_context)
    rescue => e
      Rails.logger.error "Erreur d'évaluation de formule: #{e.message}"
      nil
    end

    private

    def create_binding_context
      # Garder issues comme relation ActiveRecord pour permettre .where(), .joins(), etc.
      issues = @project.issues
      project = @project

      # Créer un binding avec les variables disponibles
      context = Object.new
      context.instance_variable_set(:@issues, issues)
      context.instance_variable_set(:@project, project)

      context.instance_eval do
        def issues
          @issues
        end

        def project
          @project
        end

        # Méthodes helper pour les calculs courants
        def sum_custom_field(field_name)
          issues.to_a.sum { |i| i.custom_field_value(field_name).to_f }
        end

        def avg_custom_field(field_name)
          return 0 if issues.count == 0
          sum_custom_field(field_name) / issues.count.to_f
        end

        def count_with_condition(&block)
          issues.to_a.count(&block)
        end

        def sum_penalties(penalty_field = 'montant_penalite')
          issues.to_a.sum do |i|
            penalty_amount = i.custom_field_value(penalty_field).to_f
            i.calculate_penalty(penalty_amount)
          end
        end

        def count_delayed_tasks
          issues.to_a.count { |i| i.calculate_delay_days > 0 }
        end

        def total_delay_days
          issues.to_a.sum { |i| [i.calculate_delay_days, 0].max }
        end

        # Fonction pour calculer la différence en jours entre deux dates
        def diff_days(date1, date2)
          return 0 if date1.nil? || date2.nil?
          
          d1 = parse_date(date1)
          d2 = parse_date(date2)
          
          return 0 if d1.nil? || d2.nil?
          
          (d2 - d1).to_i
        end

        # Fonction helper pour parser les dates
        def parse_date(date_value)
          return date_value.to_date if date_value.respond_to?(:to_date)
          return Date.parse(date_value.to_s) if date_value.is_a?(String)
          date_value
        rescue
          nil
        end

        # Fonctions d'agrégation
        def min(values)
          return 0 if values.nil? || values.empty?
          values.compact.min || 0
        end

        def max(values)
          return 0 if values.nil? || values.empty?
          values.compact.max || 0
        end

        def avg(values)
          return 0 if values.nil? || values.empty?
          compact_values = values.compact
          return 0 if compact_values.empty?
          compact_values.sum.to_f / compact_values.size
        end

        binding
      end
    end
  end
end

