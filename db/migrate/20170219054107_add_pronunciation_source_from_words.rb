class AddPronunciationSourceFromWords < ActiveRecord::Migration[5.0]
  def change
    add_column :words, :pronunciation_source, :string
  end
end
