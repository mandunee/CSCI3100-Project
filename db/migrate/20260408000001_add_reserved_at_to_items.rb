class AddReservedAtToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :reserved_at, :datetime
  end
end
