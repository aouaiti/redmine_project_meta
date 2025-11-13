class ProjectMetaCalculator
  attr_reader :project

  def self.calculate_for_project(project)
    new(project).calculate
  end

  def initialize(project)
    @project = project
  end

  def calculate
    return unless project&.module_enabled?(:project_meta)

    begin
      project.calculate_meta_fields
    rescue => e
      Rails.logger.error "Erreur lors du calcul des champs méta: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
    end
  end
end

