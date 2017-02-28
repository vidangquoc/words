class AddIsParsedToSyllables < ActiveRecord::Migration[5.0]
  def change
    add_column :syllables, :is_parsed, :boolean, default: false
  end
end
