class SpawnedTaskRulesController < ApplicationController
  before_action :find_project
  before_action :authorize_global

  def index
    @rules = @project.spawned_task_rules.order(:name)
  end

  def new
    @rule = @project.spawned_task_rules.new
    @trackers = @project.trackers
    @priorities = IssuePriority.all
  end

  def create
    @rule = @project.spawned_task_rules.new(rule_params)

    if @rule.save
      flash[:notice] = l(:notice_successful_create)
      redirect_to project_spawned_task_rules_path(@project)
    else
      @trackers = @project.trackers
      @priorities = IssuePriority.all
      render :new
    end
  end

  def edit
    @rule = @project.spawned_task_rules.find(params[:id])
    @trackers = @project.trackers
    @priorities = IssuePriority.all
  end

  def update
    @rule = @project.spawned_task_rules.find(params[:id])

    if @rule.update(rule_params)
      flash[:notice] = l(:notice_successful_update)
      redirect_to project_spawned_task_rules_path(@project)
    else
      @trackers = @project.trackers
      @priorities = IssuePriority.all
      render :edit
    end
  end

  def destroy
    @rule = @project.spawned_task_rules.find(params[:id])
    @rule.destroy
    flash[:notice] = l(:notice_successful_delete)
    redirect_to project_spawned_task_rules_path(@project)
  end

  def toggle
    @rule = @project.spawned_task_rules.find(params[:id])
    @rule.toggle_active
    flash[:notice] = l(:notice_successful_update)
    redirect_to project_spawned_task_rules_path(@project)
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

  def rule_params
    params.require(:spawned_task_rule).permit(
      :name, :description, :condition, :task_subject, :task_description,
      :tracker_id, :priority_id, :is_active, :allow_duplicates,
      custom_field_values: {}
    )
  end
end

