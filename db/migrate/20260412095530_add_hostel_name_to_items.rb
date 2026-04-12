class AddHostelNameToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :hostel_name, :string
  end
end
