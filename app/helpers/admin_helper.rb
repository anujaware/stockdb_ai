module AdminHelper
  def process_natural_language_query(question)
    # 1️⃣ Configure Ollama once
    RubyLLM.configure do |config|
      config.ollama_api_base = "http://localhost:11434/v1"
    end

    # Two chats: one for NL→SQL (duckdb-nsql), one for summarization (llama3.2)
    sql_chat   = RubyLLM.chat(model: "duckdb-nsql", provider: :ollama)
    llama_chat = RubyLLM.chat(model: "llama3.2",    provider: :ollama)

    begin
      # 2️⃣ Generate SQL with duckdb-nsql
      sql_prompt = <<~PROMPT
        Database schema for a stock market application:
        
        COMPANIES table:
        - id (primary key)
        - name (company name like "Apple Inc.")
        - symbol (stock symbol like "AAPL")
        - sector (like "Technology", "Financial Services", "Healthcare")
        - industry (like "Consumer Electronics", "Banking", "Pharmaceuticals")
        - market_cap (market capitalization in dollars)
        - founded_year (year company was founded)
        - description (company description)
        
        STOCKS table:
        - id (primary key)
        - company_id (foreign key to companies)
        - price (current stock price)
        - volume (trading volume)
        - change_percent (daily change percentage)
        - high_52_week (52-week high price)
        - low_52_week (52-week low price)
        - pe_ratio (price-to-earnings ratio)
        - dividend_yield (dividend yield percentage)
        - market_cap (market capitalization)
        - last_updated (timestamp of last update)
        
        PORTFOLIOS table:
        - id (primary key)
        - user_id (foreign key to users)
        - stock_id (foreign key to stocks)
        - quantity (number of shares)
        - purchase_price (price when purchased)
        - purchase_date (date of purchase)
        
        USERS table:
        - id (primary key)
        - name (user name)
        - email (user email)
        - status (active, inactive, pending)
        - created_at (registration date)

        To find tech stocks, use: SELECT * FROM stocks JOIN companies ON stocks.company_id = companies.id WHERE companies.sector = 'Technology'
        To find gaining stocks, use: SELECT * FROM stocks WHERE change_percent > 0
        To find companies by market cap, use: SELECT * FROM companies WHERE market_cap > 1000000000

        Convert the following question into a valid SQL query using the correct table names and relationships.
        Only respond with the SQL.

        Question: "#{question}"
      PROMPT

      sql_response = sql_chat.ask(sql_prompt)
      sql_query = sql_response.content.strip

      # 3️⃣ Execute the generated SQL with ActiveRecord
      rows = ActiveRecord::Base.connection.exec_query(sql_query).to_a

      # 4️⃣ Summarize results with llama3.2
      summary_prompt = <<~PROMPT
        The user asked: "#{question}"

        Here are the SQL results (JSON):
        #{rows.to_json}

        Provide a short, clear natural-language summary of these results.
      PROMPT

      summary_response = llama_chat.ask(summary_prompt)
      summary = summary_response.content.strip

      {
        success: true,
        data: rows,
        summary: summary,
        query_type: "duckdb_nsql",
        sql_generated: sql_query
      }
    rescue => e
      Rails.logger.error "Query failed: #{e.message}"
      {
        success: false,
        error: "Error: #{e.message}",
        suggestion: "Try rephrasing your question. Examples: 'Show me all tech stocks', 'Which stocks are gaining today?', 'List companies by market cap', 'Show me user portfolios'"
      }
    end
  end
end
