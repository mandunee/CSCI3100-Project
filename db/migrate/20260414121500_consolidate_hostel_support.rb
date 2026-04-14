class ConsolidateHostelSupport < ActiveRecord::Migration[8.1]
  class College < ApplicationRecord
    self.table_name = "colleges"
  end

  class User < ApplicationRecord
    self.table_name = "users"
  end

  class Item < ApplicationRecord
    self.table_name = "items"
  end

  class Hostel < ApplicationRecord
    self.table_name = "hostels"
  end

  def up
    create_hostels_table_unless_exists
    add_user_hostel_reference_unless_exists
    remove_legacy_item_location_columns
    canonicalize_college_names
    seed_hostels_if_empty
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Consolidated hostel migration cannot be safely reversed"
  end

  private

  def create_hostels_table_unless_exists
    return if table_exists?(:hostels)

    create_table :hostels do |t|
      t.string :name, null: false
      t.references :college, null: true, foreign_key: true
      t.decimal :latitude, precision: 10, scale: 6, null: false
      t.decimal :longitude, precision: 10, scale: 6, null: false

      t.timestamps
    end

    add_index :hostels, :name, unique: true
  end

  def add_user_hostel_reference_unless_exists
    return if column_exists?(:users, :hostel_id)

    add_reference :users, :hostel, null: true, foreign_key: true
  end

  def remove_legacy_item_location_columns
    remove_reference :items, :hostel, foreign_key: true, index: true if column_exists?(:items, :hostel_id)
    remove_column :items, :hostel_name, :string if column_exists?(:items, :hostel_name)
  end

  def canonicalize_college_names
    canonicalize("S. H. Ho College", "S.H. Ho College")
    canonicalize("C.W. Chu College", "CW Chu College")
  end

  def canonicalize(old_name, new_name)
    old_college = College.find_by(name: old_name)
    return unless old_college

    new_college = College.find_by(name: new_name)

    if new_college
      User.where(college_id: old_college.id).update_all(college_id: new_college.id)
      Item.where(college_id: old_college.id).update_all(college_id: new_college.id)
      Hostel.where(college_id: old_college.id).update_all(college_id: new_college.id)
      old_college.destroy!
    else
      old_college.update!(name: new_name)
    end
  end

  def seed_hostels_if_empty
    return unless Hostel.count.zero?

    Rails.application.load_seed
  end
end