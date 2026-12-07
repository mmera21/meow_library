class AddUniqueIndexesToProvinces < ActiveRecord::Migration[7.2]
  def change
    add_index :provinces, :name, unique: true
    add_index :provinces, :code, unique: true
  end
end