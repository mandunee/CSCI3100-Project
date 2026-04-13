class AddLocationIsPublicToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :location_is_public, :boolean, default: true
  end
end