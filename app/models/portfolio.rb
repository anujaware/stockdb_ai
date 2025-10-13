class Portfolio < ApplicationRecord
  belongs_to :user
  belongs_to :stock

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :purchase_price, presence: true, numericality: { greater_than: 0 }
  validates :purchase_date, presence: true

  scope :profitable, -> { joins(:stock).where('stocks.price > portfolios.purchase_price') }
  scope :losing, -> { joins(:stock).where('stocks.price < portfolios.purchase_price') }
  scope :recent_purchases, -> { where('purchase_date > ?', 30.days.ago) }
  scope :by_user, ->(user) { where(user: user) }
  scope :by_stock, ->(stock) { where(stock: stock) }

  def current_value
    quantity * stock.price
  end

  def total_invested
    quantity * purchase_price
  end

  def gain_loss
    current_value - total_invested
  end

  def gain_loss_percent
    return 0 if total_invested == 0
    (gain_loss / total_invested * 100).round(2)
  end

  def is_profitable?
    gain_loss > 0
  end

  def is_losing?
    gain_loss < 0
  end

  def days_held
    (Date.current - purchase_date).to_i
  end

  def annualized_return
    return 0 if days_held == 0
    (gain_loss_percent * 365.0 / days_held).round(2)
  end
end

