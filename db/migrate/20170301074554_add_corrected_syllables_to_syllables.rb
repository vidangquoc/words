class AddCorrectedSyllablesToSyllables < ActiveRecord::Migration[5.0]
  def change
    add_column :syllables, :corrected_consonant, :string
    add_column :syllables, :corrected_vowel, :string
    add_column :syllables, :corrected_single_consonant, :string
    add_column :syllables, :corrected_single_vowel, :string
  end
end
