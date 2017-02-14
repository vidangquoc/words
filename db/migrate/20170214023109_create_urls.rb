class CreateUrls < ActiveRecord::Migration[5.0]
  def change
    create_table :urls do |t|
      t.string :url
      t.boolean :is_word_parsed, default: false
      t.boolean :is_url_scrawed, default: false
    end
  end
end