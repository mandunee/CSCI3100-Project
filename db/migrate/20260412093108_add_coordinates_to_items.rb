class AddCoordinatesToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :latitude, :float unless column_exists?(:items, :latitude)
    add_column :items, :longitude, :float unless column_exists?(:items, :longitude)
  end
end
