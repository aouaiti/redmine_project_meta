class ProjectMetaValue < ApplicationRecord
  self.table_name = 'project_meta_values'
  belongs_to :project

  validates :field_name, presence: true
  validates :project_id, presence: true

  # No serialization needed - store as text

  # Convertir la valeur selon le type
  def typed_value(field_type = 'string')
    case field_type
    when 'integer'
      value.to_i
    when 'float'
      value.to_f
    when 'boolean'
      [true, 'true', '1', 1].include?(value)
    when 'date'
      value.is_a?(String) ? Date.parse(value) : value
    else
      value.to_s
    end
  rescue
    value
  end
end

