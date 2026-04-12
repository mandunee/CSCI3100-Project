class AddLocationPrivacyToItems < ActiveRecord::Migration[8.0]
  def change
    add_column :items, :location_is_public, :boolean, default: true
  end
end
