class Stock < ApplicationRecord
  belongs_to :company
  has_many :portfolios, dependent: :destroy

  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :volume, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :change_percent, presence: true
  validates :high_52_week, presence: true, numericality: { greater_than: 0 }
  validates :low_52_week, presence: true, numericality: { greater_than: 0 }
  validates :market_cap, presence: true, numericality: { greater_than: 0 }
  validates :last_updated, presence: true

  scope :gaining, -> { where('change_percent > 0') }
  scope :losing, -> { where('change_percent < 0') }
  scope :high_volume, -> { where('volume > ?', 1_000_000) }
  scope :low_volume, -> { where('volume < ?', 100_000) }
  scope :high_pe, -> { where('pe_ratio > ?', 25) }
  scope :low_pe, -> { where('pe_ratio < ?', 15) }
  scope :high_dividend, -> { where('dividend_yield > ?', 3.0) }
  scope :recent, -> { where('last_updated > ?', 1.day.ago) }
  scope :by_price_range, ->(min, max) { where(price: min..max) }
  scope :by_sector, ->(sector) { joins(:company).where(companies: { sector: sector }) }
  scope :by_industry, ->(industry) { joins(:company).where(companies: { industry: industry }) }

  def price_change_amount
    (price * change_percent / 100).round(2)
  end

  def previous_close
    price - price_change_amount
  end

  def is_gaining?
    change_percent > 0
  end

  def is_losing?
    change_percent < 0
  end

  def is_flat?
    change_percent == 0
  end

  def price_vs_52_week_high
    ((price - high_52_week) / high_52_week * 100).round(2)
  end

  def price_vs_52_week_low
    ((price - low_52_week) / low_52_week * 100).round(2)
  end

  def market_cap_formatted
    if market_cap >= 1_000_000_000
      "$#{(market_cap / 1_000_000_000).round(1)}B"
    elsif market_cap >= 1_000_000
      "$#{(market_cap / 1_000_000).round(1)}M"
    else
      "$#{market_cap.round(0)}"
    end
  end
end

