class HomeController < ApplicationController
  def index
    query = params[:query].to_s.strip

    if query.present?
      @items = Item.search_by_keyword(query).includes(:user)
      @suggestion = Item.suggest_keyword(query)
    else
      @items = Item.all.includes(:user)
    end
  end
end