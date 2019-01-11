class AddIndexOnContentOfWords < ActiveRecord::Migration[5.2]
  def change
    add_index :words, :content
  end
end
