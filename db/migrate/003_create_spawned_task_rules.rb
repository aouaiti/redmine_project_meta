class CreateSpawnedTaskRules < ActiveRecord::Migration[6.1]
  def change
    create_table :spawned_task_rules do |t|
      t.integer :project_id, null: false
      t.string :name, null: false
      t.text :description
      t.text :condition, null: false
      t.string :task_subject, null: false
      t.text :task_description
      t.integer :tracker_id
      t.integer :priority_id
      t.boolean :is_active, default: true
      t.boolean :allow_duplicates, default: false
      t.text :custom_field_values
      
      t.timestamps
    end
    
    add_index :spawned_task_rules, :project_id
    add_index :spawned_task_rules, [:project_id, :name]
  end
end

