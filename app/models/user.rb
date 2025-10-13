class User < ApplicationRecord
  has_many :orders, dependent: :destroy
  has_many :portfolios, dependent: :destroy
  has_many :stocks, through: :portfolios

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :status, inclusion: { in: %w[active inactive pending] }

  scope :active, -> { where(status: "active") }
  scope :inactive, -> { where(status: "inactive") }
  scope :recent, -> { where("created_at > ?", 30.days.ago) }

  def portfolio_value
    portfolios.sum(&:current_value)
  end

  def total_invested
    portfolios.sum(&:total_invested)
  end

  def portfolio_gain_loss
    portfolio_value - total_invested
  end

  def portfolio_gain_loss_percent
    return 0 if total_invested == 0
    (portfolio_gain_loss / total_invested * 100).round(2)
  end

  def top_performing_stock
    portfolios.max_by(&:gain_loss_percent)
  end

  def worst_performing_stock
    portfolios.min_by(&:gain_loss_percent)
  end
end
