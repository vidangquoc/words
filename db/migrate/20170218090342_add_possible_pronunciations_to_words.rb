class AddPossiblePronunciationsToWords < ActiveRecord::Migration[5.0]
  def change
    add_column :words, :possible_pronunciations, :string
  end
end
