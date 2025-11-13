class ProjectMetaBuilderController < ApplicationController
  before_action :find_project
  before_action :authorize_global

  # GET /projects/:project_id/meta_builder/tasks
  def tasks
    # Inclure les tâches du projet et de tous ses sous-projets
    project_ids = @project.self_and_descendants.pluck(:id)
    @issues = Issue.where(project_id: project_ids).includes(:project, :tracker, :status).order('projects.lft, issues.subject')
    
    tasks_data = @issues.map do |issue|
      # Calculer l'indentation basée sur la hiérarchie du projet
      project_indent = calculate_project_indent(@project, issue.project)
      
      {
        id: issue.id,
        subject: issue.subject,
        tracker: issue.tracker.name,
        status: issue.status.name,
        project_id: issue.project_id,
        project_name: issue.project.name,
        project_indent: project_indent,
        is_sub_project: issue.project_id != @project.id,
        # Les champs standard
        standard_fields: get_standard_fields(issue),
        # Les champs personnalisés
        custom_fields: get_custom_fields(issue)
      }
    end
    
    render json: tasks_data
  end

  # GET /projects/:project_id/meta_builder/project_fields
  def project_fields
    fields_data = {
      standard_fields: get_project_standard_fields,
      custom_fields: get_project_custom_fields,
      meta_fields: get_project_meta_fields
    }
    
    render json: fields_data
  end

  # POST /projects/:project_id/meta_builder/generate_formula
  def generate_formula
    operation = params[:operation] # sum, count, avg, etc.
    source_type = params[:source_type] # task, project
    field_name = params[:field_name]
    filter = params[:filter] # optional
    
    formula = build_formula(operation, source_type, field_name, filter)
    
    render json: { formula: formula, preview: preview_result(formula) }
  end

  # POST /projects/:project_id/meta_builder/test_formula
  def test_formula
    formula = params[:formula]
    
    if formula.blank?
      render json: { error: 'Formule vide' }
      return
    end
    
    result = preview_result(formula)
    
    render json: { result: result }
  rescue => e
    render json: { error: e.message }
  end

  private

  def find_project
    @project = Project.find(params[:project_id])
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def authorize_global
    return render_403 unless User.current.allowed_to?(:manage_project_meta, @project)
  end

  def get_standard_fields(issue)
    [
      { name: 'subject', label: 'Sujet', type: 'string', value: issue.subject },
      { name: 'description', label: 'Description', type: 'text', value: issue.description },
      { name: 'start_date', label: 'Date début', type: 'date', value: issue.start_date },
      { name: 'due_date', label: 'Date échéance', type: 'date', value: issue.due_date },
      { name: 'done_ratio', label: '% Réalisé', type: 'integer', value: issue.done_ratio },
      { name: 'estimated_hours', label: 'Temps estimé', type: 'float', value: issue.estimated_hours },
      { name: 'created_on', label: 'Date création', type: 'datetime', value: issue.created_on },
      { name: 'updated_on', label: 'Date MAJ', type: 'datetime', value: issue.updated_on },
      { name: 'closed_on', label: 'Date fermeture', type: 'datetime', value: issue.closed_on }
    ]
  end

  def get_custom_fields(issue)
    issue.custom_field_values.map do |cfv|
      {
        name: cfv.custom_field.name,
        label: cfv.custom_field.name,
        type: cfv.custom_field.field_format,
        value: cfv.value
      }
    end
  end

  def get_project_standard_fields
    [
      { name: 'name', label: 'Nom du projet', type: 'string' },
      { name: 'identifier', label: 'Identifiant', type: 'string' },
      { name: 'description', label: 'Description', type: 'text' },
      { name: 'created_on', label: 'Date création', type: 'datetime' },
      { name: 'updated_on', label: 'Date MAJ', type: 'datetime' }
    ]
  end

  def get_project_custom_fields
    @project.custom_field_values.map do |cfv|
      {
        name: cfv.custom_field.name,
        label: cfv.custom_field.name,
        type: cfv.custom_field.field_format
      }
    end
  end

  def get_project_meta_fields
    @project.project_meta_fields.map do |field|
      {
        name: field.name,
        label: field.label,
        type: field.field_type
      }
    end
  end

  def build_formula(operation, source_type, field_name, filter = nil)
    case operation
    when 'sum'
      build_sum_formula(source_type, field_name, filter)
    when 'count'
      build_count_formula(source_type, filter)
    when 'avg'
      build_avg_formula(source_type, field_name, filter)
    when 'min'
      build_min_formula(source_type, field_name, filter)
    when 'max'
      build_max_formula(source_type, field_name, filter)
    else
      "# Opération non supportée"
    end
  end

  def build_sum_formula(source_type, field_name, filter)
    if source_type == 'task'
      base = "issues"
      base += apply_filter(filter) if filter.present?
      "#{base}.sum { |i| (i.#{safe_field_accessor(field_name)} || 0).to_f }"
    else
      "project.#{safe_field_accessor(field_name)}.to_f"
    end
  end

  def build_count_formula(source_type, filter)
    base = "issues"
    base += apply_filter(filter) if filter.present?
    "#{base}.count"
  end

  def build_avg_formula(source_type, field_name, filter)
    if source_type == 'task'
      base = "issues"
      base += apply_filter(filter) if filter.present?
      sum = "#{base}.sum { |i| (i.#{safe_field_accessor(field_name)} || 0).to_f }"
      count = "#{base}.count"
      "#{count} > 0 ? #{sum} / #{count}.to_f : 0"
    end
  end

  def build_min_formula(source_type, field_name, filter)
    base = "issues"
    base += apply_filter(filter) if filter.present?
    "#{base}.map { |i| i.#{safe_field_accessor(field_name)} }.compact.min"
  end

  def build_max_formula(source_type, field_name, filter)
    base = "issues"
    base += apply_filter(filter) if filter.present?
    "#{base}.map { |i| i.#{safe_field_accessor(field_name)} }.compact.max"
  end

  def safe_field_accessor(field_name)
    # Pour les champs personnalisés, utiliser custom_field_value
    if is_custom_field?(field_name)
      "custom_field_value('#{field_name}')"
    else
      field_name
    end
  end

  def is_custom_field?(field_name)
    # Vérifier si c'est un champ personnalisé
    standard_fields = %w[subject description start_date due_date done_ratio estimated_hours created_on updated_on closed_on]
    !standard_fields.include?(field_name)
  end

  def apply_filter(filter)
    case filter['type']
    when 'status'
      ".where(status: IssueStatus.where(name: '#{filter['value']}'))"
    when 'tracker'
      ".where(tracker: Tracker.where(name: '#{filter['value']}'))"
    when 'overdue'
      ".select { |i| i.calculate_delay_days > 0 }"
    else
      ""
    end
  end

  def preview_result(formula)
    begin
      evaluator = RedmineProjectMeta::FormulaEvaluator.new(@project, formula)
      evaluator.evaluate
    rescue => e
      "Erreur: #{e.message}"
    end
  end

  def calculate_project_indent(base_project, target_project)
    # Calculer le niveau d'indentation basé sur la hiérarchie réelle
    if base_project.id == target_project.id
      0
    else
      # Compter le nombre de niveaux entre le projet de base et le projet cible
      # en comptant les ancêtres du projet cible qui sont descendants du projet de base
      ancestors = target_project.ancestors.to_a
      base_index = ancestors.index { |p| p.id == base_project.id }
      
      if base_index
        # Le niveau = nombre d'ancêtres après le projet de base
        ancestors.length - base_index - 1
      else
        0
      end
    end
  end
end

