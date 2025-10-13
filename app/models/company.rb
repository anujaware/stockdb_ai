class Company < ApplicationRecord
  has_many :stocks, dependent: :destroy
  has_many :portfolios, through: :stocks

  validates :name, presence: true
  validates :symbol, presence: true, uniqueness: true
  validates :sector, presence: true
  validates :industry, presence: true
  validates :market_cap, presence: true, numericality: { greater_than: 0 }
  validates :founded_year, presence: true, numericality: { greater_than: 1700, less_than_or_equal_to: Date.current.year }

  scope :by_sector, ->(sector) { where(sector: sector) }
  scope :by_industry, ->(industry) { where(industry: industry) }
  scope :large_cap, -> { where('market_cap > ?', 10_000_000_000) } # > $10B
  scope :mid_cap, -> { where('market_cap BETWEEN ? AND ?', 2_000_000_000, 10_000_000_000) } # $2B - $10B
  scope :small_cap, -> { where('market_cap < ?', 2_000_000_000) } # < $2B
  scope :recently_founded, -> { where('founded_year > ?', 10.years.ago.year) }
  scope :established, -> { where('founded_year < ?', 20.years.ago.year) }

  def current_stock
    stocks.order(last_updated: :desc).first
  end

  def latest_price
    current_stock&.price
  end

  def price_change_today
    current_stock&.change_percent
  end

  def trading_volume
    current_stock&.volume
  end
end
