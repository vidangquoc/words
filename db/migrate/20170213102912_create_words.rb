class CreateWords < ActiveRecord::Migration[5.0]
  def change
    create_table :words do |t|
      t.string :content
      t.boolean :pronunciation_fetched, default: false
      t.integer :pronunciation_fetched_times, default: 0
      t.integer :frequency, default: 0
    end
  end
end
