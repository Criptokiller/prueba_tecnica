class AddDiscardedAtToClients < ActiveRecord::Migration[8.1]
  def change
    add_column :clients, :discarded_at, :datetime
  end
end
