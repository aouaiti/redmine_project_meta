class ProjectMetaFieldsController < ApplicationController
  before_action :find_project
  before_action :authorize_global

  def index
    @meta_fields = @project.project_meta_fields.order(:position, :name)
  end

  def new
    # Rediriger vers la sélection du type
    redirect_to select_type_project_project_meta_fields_path(@project)
  end

  def select_type
    # Vue pour choisir entre calculé et manuel
  end

  def new_calculated
    @meta_field = @project.project_meta_fields.new(is_calculated: true)
    render :formula_builder
  end

  def new_manual
    @meta_field = @project.project_meta_fields.new(is_calculated: false)
  end

  def create
    @meta_field = @project.project_meta_fields.new(meta_field_params)

    respond_to do |format|
      if @meta_field.save
        # Calculer immédiatement le champ si c'est un champ calculé
        if @meta_field.is_calculated?
          ProjectMetaCalculator.calculate_for_project(@project)
        end
        
        format.html do
          flash[:notice] = l(:notice_successful_create)
          redirect_to project_meta_index_path(project_id: @project.id)
        end
      else
        format.html do
          # Rendre le bon template selon le type de champ
          if @meta_field.is_calculated?
            render :formula_builder
          else
            render :new_manual
          end
        end
      end
    end
  end

  def edit
    @meta_field = @project.project_meta_fields.find(params[:id])
  end

  def update
    @meta_field = @project.project_meta_fields.find(params[:id])

    respond_to do |format|
      if @meta_field.update(meta_field_params)
        # Recalculer le champ si c'est un champ calculé
        if @meta_field.is_calculated?
          ProjectMetaCalculator.calculate_for_project(@project)
        end
        
        format.html do
          flash[:notice] = l(:notice_successful_update)
          redirect_to project_meta_index_path(project_id: @project.id)
        end
      else
        format.html { render :edit }
      end
    end
  end

  def destroy
    @meta_field = @project.project_meta_fields.find(params[:id])
    @meta_field.destroy
    
    respond_to do |format|
      format.html do
        flash[:notice] = l(:notice_successful_delete)
        redirect_to project_meta_index_path(project_id: @project.id)
      end
    end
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

  def meta_field_params
    params.require(:project_meta_field).permit(
      :name, :label, :field_type, :formula, :description,
      :is_calculated, :is_visible, :position
    )
  end
end

