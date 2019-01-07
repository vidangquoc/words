class AddConsonantVowelConsonantToSyllables < ActiveRecord::Migration[5.2]
  def change
    add_column :syllables, :consonant_vowel_consonant, :string
  end
end
