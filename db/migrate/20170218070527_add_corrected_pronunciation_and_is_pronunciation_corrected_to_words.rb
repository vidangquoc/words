class AddCorrectedPronunciationAndIsPronunciationCorrectedToWords < ActiveRecord::Migration[5.0]
  def change
    add_column :words, :corrected_pronunciation, :string
    add_column :words, :is_pronunciation_corrected, :boolean, default: false
  end
end
