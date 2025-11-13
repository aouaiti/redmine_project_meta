class CreateProjectMetaValues < ActiveRecord::Migration[6.1]
  def change
    create_table :project_meta_values do |t|
      t.integer :project_id, null: false
      t.string :field_name, null: false
      t.text :value
      
      t.timestamps
    end
    
    add_index :project_meta_values, :project_id
    add_index :project_meta_values, [:project_id, :field_name], unique: true
  end
end

