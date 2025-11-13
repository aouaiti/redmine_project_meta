class ProjectMetaController < ApplicationController
  before_action :find_project
  before_action :authorize_global

  def index
    @meta_fields = @project.project_meta_fields.order(:position, :name)
    @meta_values = @project.project_meta_values.index_by(&:field_name)
    @spawned_rules = @project.spawned_task_rules.order(:name)

    # Recalculer les champs si demandé
    if params[:recalculate]
      ProjectMetaCalculator.calculate_for_project(@project)
      flash[:notice] = l(:notice_meta_recalculated)
      redirect_to project_meta_index_path(project_id: @project.id)
      return
    end
    
    respond_to do |format|
      format.html { render :index_improved }
      format.csv do
        send_data generate_csv, 
                  filename: "metadonnees_#{@project.identifier}_#{Date.today}.csv",
                  type: 'text/csv; charset=utf-8; header=present',
                  disposition: 'attachment'
      end
      format.md do
        send_data generate_markdown, 
                  filename: "metadonnees_#{@project.identifier}_#{Date.today}.md",
                  type: 'text/markdown; charset=utf-8',
                  disposition: 'attachment'
      end
    end
  end

  def show
    @meta_field = @project.project_meta_fields.find(params[:id])
  end

  def new
    @meta_field = @project.project_meta_fields.new
  end

  def create
    @meta_field = @project.project_meta_fields.new(meta_field_params)

    if @meta_field.save
      flash[:notice] = l(:notice_successful_create)
      redirect_to project_meta_index_path(@project)
    else
      render :new
    end
  end

  def edit
    @meta_field = @project.project_meta_fields.find(params[:id])
  end

  def update
    @meta_field = @project.project_meta_fields.find(params[:id])

    if @meta_field.update(meta_field_params)
      # Recalculer si c'est un champ calculé
      if @meta_field.is_calculated?
        ProjectMetaCalculator.calculate_for_project(@project)
      end

      flash[:notice] = l(:notice_successful_update)
      redirect_to project_meta_index_path(@project)
    else
      render :edit
    end
  end

  def destroy
    @meta_field = @project.project_meta_fields.find(params[:id])
    @meta_field.destroy
    flash[:notice] = l(:notice_successful_delete)
    redirect_to project_meta_index_path(@project)
  end

  def update_manual_values
    # Mettre à jour les valeurs des champs manuels
    params[:manual_values]&.each do |field_name, value|
      meta_value = @project.project_meta_values.find_or_initialize_by(field_name: field_name)
      meta_value.value = value
      meta_value.save
    end
    
    flash[:notice] = 'Valeurs manuelles mises à jour avec succès'
    redirect_to project_meta_index_path(project_id: @project.id)
  end

  private

  def find_project
    @project = Project.find(params[:project_id])
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def authorize_global
    return render_403 unless User.current.allowed_to?(:view_project_meta, @project)
  end

  def meta_field_params
    params.require(:project_meta_field).permit(
      :name, :label, :field_type, :formula, :description,
      :is_calculated, :is_visible, :position
    )
  end
  
  def generate_csv
    require 'csv'
    
    CSV.generate(headers: true, col_sep: ';', encoding: 'UTF-8') do |csv|
      # En-têtes
      csv << ['Label', 'Valeur']
      
      # Données - Seulement label et valeur
      @meta_fields.each do |field|
        value = @meta_values[field.name]&.value || 'N/A'
        csv << [
          field.label,
          value
        ]
      end
      
      # Ligne de séparation
      csv << []
      
      # Informations projet
      csv << ['Informations du projet']
      csv << ['Nom', @project.name]
      csv << ['Identifiant', @project.identifier]
      csv << ['Date d\'export', DateTime.now.strftime('%Y-%m-%d %H:%M:%S')]
      csv << ['Nombre de champs', @meta_fields.count]
      csv << ['Nombre de tâches', @project.issues.count]
    end
  end

  def generate_markdown
    md = []
    
    # Titre principal
    md << "# 📊 Métadonnées du projet : #{@project.name}"
    md << ""
    md << "> **Projet** : #{@project.name}  "
    md << "> **Identifiant** : `#{@project.identifier}`  "
    md << "> **Date d'export** : #{DateTime.now.strftime('%Y-%m-%d %H:%M:%S')}  "
    md << ""
    md << "---"
    md << ""
    
    # Table des métadonnées
    md << "## 📋 Tableau des métadonnées"
    md << ""
    md << "| Label | Type | Valeur |"
    md << "|-------|------|--------|"
    
    @meta_fields.each do |field|
      value = @meta_values[field.name]&.value || 'N/A'
      type_badge = field.is_calculated? ? '🧮 Calculé' : '✍️ Manuel'
      # Échapper les pipes dans les valeurs pour ne pas casser le tableau Markdown
      escaped_value = value.to_s.gsub('|', '\\|')
      md << "| #{field.label} | #{type_badge} | #{escaped_value} |"
    end
    
    md << ""
    md << "---"
    md << ""
    
    # Section détails
    md << "## 📊 Détails par champ"
    md << ""
    
    @meta_fields.each do |field|
      value = @meta_values[field.name]&.value || 'N/A'
      
      md << "### #{field.label}"
      md << ""
      md << "- **Nom du champ** : `#{field.name}`"
      md << "- **Type** : #{field.is_calculated? ? '🧮 Calculé' : '✍️ Manuel'}"
      md << "- **Type de donnée** : `#{field.field_type}`"
      md << "- **Valeur actuelle** : **#{value}**"
      
      if field.description.present?
        md << "- **Description** : #{field.description}"
      end
      
      if field.is_calculated? && field.formula.present?
        md << ""
        md << "**Formule :**"
        md << "```ruby"
        md << field.formula
        md << "```"
      end
      
      md << ""
    end
    
    # Statistiques du projet
    md << "---"
    md << ""
    md << "## 📈 Statistiques du projet"
    md << ""
    md << "| Métrique | Valeur |"
    md << "|----------|--------|"
    md << "| Nombre de champs de métadonnées | #{@meta_fields.count} |"
    md << "| Champs calculés | #{@meta_fields.count { |f| f.is_calculated? }} |"
    md << "| Champs manuels | #{@meta_fields.count { |f| !f.is_calculated? }} |"
    md << "| Nombre total de tâches | #{@project.issues.count} |"
    md << "| Date de création du projet | #{@project.created_on.strftime('%Y-%m-%d')} |"
    md << ""
    md << "---"
    md << ""
    md << "*Document généré automatiquement par le plugin Redmine Project Meta*"
    
    md.join("\n")
  end
end

