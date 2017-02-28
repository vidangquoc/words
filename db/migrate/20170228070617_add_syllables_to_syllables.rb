class AddSyllablesToSyllables < ActiveRecord::Migration[5.0]
  def change
    add_column :syllables, :consonant, :string
    add_column :syllables, :vowel, :string
    add_column :syllables, :single_consonant, :string
    add_column :syllables, :single_vowel, :string
    add_column :syllables, :leading_consonants, :string
    add_column :syllables, :ending_consonants, :string
  end
end
