class ProjectMetaField < ApplicationRecord
  self.table_name = 'project_meta_fields'
  belongs_to :project
  
  validates :name, presence: true, uniqueness: { scope: :project_id }
  validates :field_type, presence: true
  validates :formula, presence: true, if: :is_calculated?

  # Types de champs disponibles
  FIELD_TYPES = %w[string integer float boolean date calculated]

  scope :calculated, -> { where(is_calculated: true) }
  scope :manual, -> { where(is_calculated: false) }

  before_save :normalize_name

  def is_calculated?
    is_calculated
  end

  def validate_formula
    return true unless is_calculated?

    begin
      RedmineProjectMeta::FormulaEvaluator.new(project, formula).evaluate
      true
    rescue => e
      errors.add(:formula, "est invalide: #{e.message}")
      false
    end
  end

  private

  def normalize_name
    self.name = name.strip.downcase.gsub(/\s+/, '_')
  end
end

