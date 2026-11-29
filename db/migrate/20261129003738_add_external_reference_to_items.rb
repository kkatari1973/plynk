class AddExternalReferenceToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :url, :string
    add_column :items, :external_source, :string
    add_column :items, :external_id, :string
  end
end
