class AddIndexToExcludedWords < ActiveRecord::Migration[5.0]
  def change
    add_index(:excluded_syllables, [:word, :syllable_type, :syllable])
  end
end
