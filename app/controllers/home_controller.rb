class HomeController < ApplicationController
  SEARCH_QUERY_MAX_LENGTH = 100

  def index
    query = normalized_query(params[:query])

    if query.present?
      @items = Item.not_sold.search_by_keyword(query).where.not(status: 'Sold').includes(:user)
      @suggestion = Item.suggest_keyword(query)
    else
      @items = Item.not_sold.includes(:user)
    end
  end

  def autocomplete
    query = normalized_query(params[:query])
    @items = query.present? ? Item.search_by_keyword(query).where.not(status: 'Sold').includes(:user) : []

    render turbo_stream: turbo_stream.update(
      "search-results", 
      partial: "home/search_results", 
      formats: [:html],
      locals: { 
        items: @items, 
        query: query
      }
    )
  end

  private

  def normalized_query(raw_query)
    raw_query.to_s.strip.first(SEARCH_QUERY_MAX_LENGTH)
  end
end