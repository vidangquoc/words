class AddCorrectedConsonantVowelConsonantToSyllables < ActiveRecord::Migration[5.2]
  def change
    add_column :syllables, :corrected_consonant_vowel_consonant, :string
  end
end
