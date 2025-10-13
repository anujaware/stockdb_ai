class CreateCompanies < ActiveRecord::Migration[8.0]
  def change
    create_table :companies do |t|
      t.string :name
      t.string :symbol
      t.string :sector
      t.string :industry
      t.decimal :market_cap
      t.integer :founded_year
      t.text :description

      t.timestamps
    end
  end
end
