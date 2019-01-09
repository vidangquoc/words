class AddSingleConsonantLastAndCorrectedSingleConsonantLastToSyllables < ActiveRecord::Migration[5.2]
  def change
    add_column :syllables, :single_consonant_last, :string
    add_column :syllables, :corrected_single_consonant_last, :string
  end
end
