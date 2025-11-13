class ProjectMetaTemplatesController < ApplicationController
  before_action :find_project
  before_action :authorize_global

  # Export template as JSON
  def export
    template = {
      version: '1.0',
      exported_at: DateTime.now.iso8601,
      source_project: {
        identifier: @project.identifier,
        name: @project.name
      },
      meta_fields: @project.project_meta_fields.map do |field|
        {
          name: field.name,
          label: field.label,
          field_type: field.field_type,
          formula: field.formula,
          description: field.description,
          is_calculated: field.is_calculated,
          is_visible: field.is_visible,
          position: field.position
        }
      end,
      task_rules: @project.spawned_task_rules.map do |rule|
        {
          name: rule.name,
          description: rule.description,
          condition: rule.condition,
          task_subject: rule.task_subject,
          task_description: rule.task_description,
          tracker_id: rule.tracker_id,
          priority_id: rule.priority_id,
          is_active: rule.is_active,
          allow_duplicates: rule.allow_duplicates,
          custom_field_values: rule.custom_field_values
        }
      end
    }

    send_data template.to_json,
              filename: "template_meta_#{@project.identifier}_#{Date.today}.json",
              type: 'application/json; charset=utf-8',
              disposition: 'attachment'
  end

  # Import template from JSON
  def import
    if request.post?
      begin
        file = params[:template_file]
        
        if file.blank?
          flash[:error] = "Veuillez sélectionner un fichier"
          redirect_to project_meta_index_path(project_id: @project.id)
          return
        end

        template_data = JSON.parse(file.read)
        
        # Import meta fields
        imported_count = 0
        template_data['meta_fields'].each do |field_data|
          # Vérifier si le champ existe déjà
          existing = @project.project_meta_fields.find_by(name: field_data['name'])
          
          if existing
            # Mettre à jour si l'option est activée
            if params[:overwrite]
              existing.update(
                label: field_data['label'],
                field_type: field_data['field_type'],
                formula: field_data['formula'],
                description: field_data['description'],
                is_calculated: field_data['is_calculated'],
                is_visible: field_data['is_visible'],
                position: field_data['position']
              )
              imported_count += 1
            end
          else
            # Créer un nouveau champ
            @project.project_meta_fields.create(
              name: field_data['name'],
              label: field_data['label'],
              field_type: field_data['field_type'],
              formula: field_data['formula'],
              description: field_data['description'],
              is_calculated: field_data['is_calculated'],
              is_visible: field_data['is_visible'],
              position: field_data['position']
            )
            imported_count += 1
          end
        end
        
        # Import task rules if present
        if template_data['task_rules']
          template_data['task_rules'].each do |rule_data|
            existing = @project.spawned_task_rules.find_by(name: rule_data['name'])
            
            unless existing
              @project.spawned_task_rules.create(
                name: rule_data['name'],
                description: rule_data['description'],
                condition: rule_data['condition'],
                task_subject: rule_data['task_subject'],
                task_description: rule_data['task_description'],
                tracker_id: rule_data['tracker_id'],
                priority_id: rule_data['priority_id'],
                is_active: rule_data['is_active'],
                allow_duplicates: rule_data['allow_duplicates'],
                custom_field_values: rule_data['custom_field_values']
              )
            end
          end
        end

        flash[:notice] = "✅ Template importé avec succès ! #{imported_count} champ(s) importé(s)."
        redirect_to project_meta_index_path(project_id: @project.id)
        
      rescue JSON::ParserError => e
        flash[:error] = "❌ Erreur : Fichier JSON invalide"
        redirect_to project_meta_index_path(project_id: @project.id)
      rescue => e
        flash[:error] = "❌ Erreur lors de l'import : #{e.message}"
        Rails.logger.error "Erreur import template: #{e.message}\n#{e.backtrace.join("\n")}"
        redirect_to project_meta_index_path(project_id: @project.id)
      end
    else
      # Show import form
      render :import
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
end

