# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Clear existing data
User.destroy_all
Order.destroy_all
Product.destroy_all
Portfolio.destroy_all
Stock.destroy_all
Company.destroy_all

# Create sample users
puts "Creating users..."
20.times do
  User.create!(
    name: Faker::Name.name,
    email: Faker::Internet.unique.email,
    status: [ 'active', 'inactive', 'pending' ].sample,
    created_at: rand(90.days.ago..Time.current)
  )
end

# Create sample companies with realistic stock market data
puts "Creating companies and stocks..."

# Tech companies
tech_companies = [
  { name: "Apple Inc.", symbol: "AAPL", sector: "Technology", industry: "Consumer Electronics", market_cap: 3_000_000_000_000, founded_year: 1976 },
  { name: "Microsoft Corporation", symbol: "MSFT", sector: "Technology", industry: "Software", market_cap: 2_800_000_000_000, founded_year: 1975 },
  { name: "Alphabet Inc.", symbol: "GOOGL", sector: "Technology", industry: "Internet", market_cap: 1_800_000_000_000, founded_year: 1998 },
  { name: "Amazon.com Inc.", symbol: "AMZN", sector: "Consumer Discretionary", industry: "E-commerce", market_cap: 1_500_000_000_000, founded_year: 1994 },
  { name: "Tesla Inc.", symbol: "TSLA", sector: "Consumer Discretionary", industry: "Electric Vehicles", market_cap: 800_000_000_000, founded_year: 2003 },
  { name: "Meta Platforms Inc.", symbol: "META", sector: "Technology", industry: "Social Media", market_cap: 700_000_000_000, founded_year: 2004 },
  { name: "NVIDIA Corporation", symbol: "NVDA", sector: "Technology", industry: "Semiconductors", market_cap: 1_200_000_000_000, founded_year: 1993 },
  { name: "Netflix Inc.", symbol: "NFLX", sector: "Communication Services", industry: "Streaming", market_cap: 200_000_000_000, founded_year: 1997 }
]

# Financial companies
financial_companies = [
  { name: "JPMorgan Chase & Co.", symbol: "JPM", sector: "Financial Services", industry: "Banking", market_cap: 450_000_000_000, founded_year: 1799 },
  { name: "Bank of America Corp.", symbol: "BAC", sector: "Financial Services", industry: "Banking", market_cap: 300_000_000_000, founded_year: 1998 },
  { name: "Wells Fargo & Company", symbol: "WFC", sector: "Financial Services", industry: "Banking", market_cap: 180_000_000_000, founded_year: 1852 },
  { name: "Goldman Sachs Group Inc.", symbol: "GS", sector: "Financial Services", industry: "Investment Banking", market_cap: 120_000_000_000, founded_year: 1869 }
]

# Healthcare companies
healthcare_companies = [
  { name: "Johnson & Johnson", symbol: "JNJ", sector: "Healthcare", industry: "Pharmaceuticals", market_cap: 400_000_000_000, founded_year: 1886 },
  { name: "Pfizer Inc.", symbol: "PFE", sector: "Healthcare", industry: "Pharmaceuticals", market_cap: 250_000_000_000, founded_year: 1849 },
  { name: "UnitedHealth Group Inc.", symbol: "UNH", sector: "Healthcare", industry: "Health Insurance", market_cap: 500_000_000_000, founded_year: 1977 }
]

# Energy companies
energy_companies = [
  { name: "Exxon Mobil Corporation", symbol: "XOM", sector: "Energy", industry: "Oil & Gas", market_cap: 400_000_000_000, founded_year: 1870 },
  { name: "Chevron Corporation", symbol: "CVX", sector: "Energy", industry: "Oil & Gas", market_cap: 300_000_000_000, founded_year: 1879 }
]

# Consumer companies
consumer_companies = [
  { name: "The Coca-Cola Company", symbol: "KO", sector: "Consumer Staples", industry: "Beverages", market_cap: 250_000_000_000, founded_year: 1892 },
  { name: "Procter & Gamble Co.", symbol: "PG", sector: "Consumer Staples", industry: "Household Products", market_cap: 350_000_000_000, founded_year: 1837 },
  { name: "Walmart Inc.", symbol: "WMT", sector: "Consumer Staples", industry: "Retail", market_cap: 400_000_000_000, founded_year: 1962 }
]

all_companies = tech_companies + financial_companies + healthcare_companies + energy_companies + consumer_companies

all_companies.each do |company_data|
  company = Company.create!(
    name: company_data[:name],
    symbol: company_data[:symbol],
    sector: company_data[:sector],
    industry: company_data[:industry],
    market_cap: company_data[:market_cap],
    founded_year: company_data[:founded_year],
    description: Faker::Lorem.paragraph(sentence_count: 3)
  )

  # Create current stock data
  base_price = rand(50.0..500.0).round(2)
  change_percent = rand(-8.0..8.0).round(2)
  current_price = (base_price * (1 + change_percent / 100)).round(2)
  
  Stock.create!(
    company: company,
    price: current_price,
    volume: rand(100_000..10_000_000),
    change_percent: change_percent,
    high_52_week: (base_price * rand(1.1..1.5)).round(2),
    low_52_week: (base_price * rand(0.6..0.9)).round(2),
    pe_ratio: rand(8.0..35.0).round(1),
    dividend_yield: rand(0.0..4.5).round(2),
    market_cap: company_data[:market_cap],
    last_updated: rand(1.hour.ago..Time.current)
  )
end

# Create sample portfolios for users
puts "Creating portfolios..."
User.active.limit(15).each do |user|
  # Each user gets 2-5 random stocks in their portfolio
  random_stocks = Stock.all.sample(rand(2..5))
  
  random_stocks.each do |stock|
    Portfolio.create!(
      user: user,
      stock: stock,
      quantity: rand(1..100),
      purchase_price: (stock.price * rand(0.7..1.3)).round(2),
      purchase_date: rand(365.days.ago.to_date..Date.current)
    )
  end
end

# Keep some legacy data for backward compatibility
puts "Creating legacy orders and products..."
categories = [ 'Electronics', 'Books', 'Clothing', 'Home', 'Sports' ]
30.times do
  Product.create!(
    name: Faker::Commerce.product_name,
    price: rand(10.0..500.0).round(2),
    category: categories.sample,
    stock: rand(0..100)
  )
end

User.find_each do |user|
  rand(0..3).times do
    Order.create!(
      user: user,
      total: rand(20.0..300.0).round(2),
      status: [ 'pending', 'completed', 'cancelled', 'refunded' ].sample,
      order_date: rand((Date.current - 60.days).to_date..Date.current)
    )
  end
end

puts "Stock market data created successfully!"
puts "Users: #{User.count}"
puts "Companies: #{Company.count}"
puts "Stocks: #{Stock.count}"
puts "Portfolios: #{Portfolio.count}"
puts "Legacy Products: #{Product.count}"
puts "Legacy Orders: #{Order.count}"
