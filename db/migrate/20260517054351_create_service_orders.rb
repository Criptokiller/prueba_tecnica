class CreateServiceOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :service_orders do |t|
      t.references :client, null: false, foreign_key: true
      t.string :title
      t.text :description
      t.string :status
      t.string :folio
      t.datetime :deleted_at

      t.timestamps
    end
  end
end
