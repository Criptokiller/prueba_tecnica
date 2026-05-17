class AddDiscardedAtToServiceOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :service_orders, :discarded_at, :datetime
  end
end
