class SpawnedTaskRule < ApplicationRecord
  self.table_name = 'spawned_task_rules'
  belongs_to :project
  belongs_to :tracker, optional: true
  belongs_to :priority, class_name: 'IssuePriority', foreign_key: 'priority_id', optional: true

  validates :name, presence: true
  validates :condition, presence: true
  validates :task_subject, presence: true

  serialize :custom_field_values, coder: JSON

  scope :active, -> { where(is_active: true) }

  # Valider la condition
  def validate_condition
    return false if condition.blank?

    begin
      # Créer un projet de test pour valider la condition
      RedmineProjectMeta::FormulaEvaluator.new(project, condition).evaluate
      true
    rescue => e
      errors.add(:condition, "est invalide: #{e.message}")
      false
    end
  end

  # Activer/désactiver la règle
  def toggle_active
    update(is_active: !is_active)
  end
end

