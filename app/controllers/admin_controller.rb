class AdminController < ApplicationController
  include AdminHelper

  def dashboard
    @stats = {
      total_users: User.count,
      active_users: User.active.count,
      total_companies: Company.count,
      total_stocks: Stock.count,
      total_portfolios: Portfolio.count,
      total_market_cap: Company.sum(:market_cap),
      gaining_stocks: Stock.gaining.count,
      losing_stocks: Stock.losing.count,
      high_volume_stocks: Stock.high_volume.count,
      tech_stocks: Stock.by_sector("Technology").count,
      financial_stocks: Stock.by_sector("Financial Services").count,
      healthcare_stocks: Stock.by_sector("Healthcare").count,
      energy_stocks: Stock.by_sector("Energy").count,
      consumer_stocks: Stock.by_sector("Consumer Staples").count + Stock.by_sector("Consumer Discretionary").count
    }

    @top_gaining_stocks = Stock.gaining.order(change_percent: :desc).limit(5)
    @top_losing_stocks = Stock.losing.order(:change_percent).limit(5)
    @high_volume_stocks = Stock.high_volume.order(volume: :desc).limit(5)
    @recent_users = User.order(created_at: :desc).limit(5)
    @sector_breakdown = Company.group(:sector).count
    @market_cap_breakdown = {
      large_cap: Company.large_cap.count,
      mid_cap: Company.mid_cap.count,
      small_cap: Company.small_cap.count
    }
  end

  def query
    @query_text = params[:query]

    if @query_text.present?
      @result = process_natural_language_query(@query_text)
      Rails.logger.info "Admin Query: #{@query_text} | Success: #{@result[:success]}"
    end

    respond_to do |format|
      format.html
      format.json { render json: @result }
    end
  end
end
