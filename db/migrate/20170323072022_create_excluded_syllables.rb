class CreateExcludedSyllables < ActiveRecord::Migration[5.0]
  def change
    create_table :excluded_syllables do |t|
      t.string :syllable_type
      t.string :word
      t.string :syllable
    end
  end
end
