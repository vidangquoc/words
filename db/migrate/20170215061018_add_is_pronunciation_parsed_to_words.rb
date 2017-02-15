class AddIsPronunciationParsedToWords < ActiveRecord::Migration[5.0]
  def change
    add_column :words, :is_pronunciation_parsed, :boolean, default: false
  end
end
