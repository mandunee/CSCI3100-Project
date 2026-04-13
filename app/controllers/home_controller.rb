class HomeController < ApplicationController
  SEARCH_QUERY_MAX_LENGTH = 100

  def index
    query = normalized_query(params[:query])

    if query.present?
      @items = Item.not_sold.search_by_keyword(query).includes(:user)
      @suggestion = Item.suggest_keyword(query)
    else
      @items = Item.not_sold.includes(:user)
    end
  end

  private

  def normalized_query(raw_query)
    raw_query.to_s.strip.first(SEARCH_QUERY_MAX_LENGTH)
  end
end