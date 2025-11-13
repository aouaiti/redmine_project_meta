get 'projects/:project_id/project_meta', to: 'project_meta#index', as: 'project_meta_index'
get 'projects/:project_id/project_meta/:id', to: 'project_meta#show', as: 'project_meta_show'
post 'projects/:project_id/project_meta/update_manual_values', to: 'project_meta#update_manual_values', as: 'update_manual_values_project_meta'
get 'projects/:project_id/meta_template/export', to: 'project_meta_templates#export', as: 'export_project_meta_template'
get 'projects/:project_id/meta_template/import', to: 'project_meta_templates#import', as: 'import_project_meta_template'
post 'projects/:project_id/meta_template/import', to: 'project_meta_templates#import'

resources :projects do
  resources :project_meta_fields, controller: 'project_meta_fields', path: 'meta_fields' do
    collection do
      get 'select_type', to: 'project_meta_fields#select_type'
      get 'new_calculated', to: 'project_meta_fields#new_calculated'
      get 'new_manual', to: 'project_meta_fields#new_manual'
    end
  end
  
  resources :spawned_task_rules, path: 'task_rules' do
    member do
      post :toggle
    end
  end
  
  # Visual formula builder routes
  get 'meta_builder/tasks', to: 'project_meta_builder#tasks'
  get 'meta_builder/project_fields', to: 'project_meta_builder#project_fields'
  get 'meta_builder/generate_formula', to: 'project_meta_builder#generate_formula'
  post 'meta_builder/test_formula', to: 'project_meta_builder#test_formula'
end

