class CreateStocks < ActiveRecord::Migration[8.0]
  def change
    create_table :stocks do |t|
      t.references :company, null: false, foreign_key: true
      t.decimal :price
      t.integer :volume
      t.decimal :change_percent
      t.decimal :high_52_week
      t.decimal :low_52_week
      t.decimal :pe_ratio
      t.decimal :dividend_yield
      t.decimal :market_cap
      t.datetime :last_updated

      t.timestamps
    end
  end
end
