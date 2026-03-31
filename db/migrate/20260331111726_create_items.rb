class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.string :title
      t.text :description
      t.integer :price
      t.string :state
      t.float :latitude
      t.float :longitude
      t.references :user, null: false, foreign_key: true
      t.references :college, null: false, foreign_key: true

      t.timestamps
    end
  end
end
