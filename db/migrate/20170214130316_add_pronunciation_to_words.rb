class AddPronunciationToWords < ActiveRecord::Migration[5.0]
  def change
    add_column :words, :pronunciation, :string
  end
end
