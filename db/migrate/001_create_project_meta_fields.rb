class CreateProjectMetaFields < ActiveRecord::Migration[6.1]
  def change
    create_table :project_meta_fields do |t|
      t.integer :project_id, null: false
      t.string :name, null: false
      t.string :label, null: false
      t.string :field_type, null: false, default: 'string'
      t.text :formula
      t.text :description
      t.boolean :is_calculated, default: false
      t.boolean :is_visible, default: true
      t.integer :position, default: 0
      
      t.timestamps
    end
    
    add_index :project_meta_fields, :project_id
    add_index :project_meta_fields, [:project_id, :name], unique: true
  end
end

