class CreateSyllables < ActiveRecord::Migration[5.0]
  def change
    create_table :syllables do |t|
      t.string :syllable
      t.integer :word_id
    end
  end
end
