class HomeController < ApplicationController
  def index
    puts "search: #{params[:query].inspect}"
    @items = if params[:query].present?
               Item.search_by_keyword(params[:query]).includes(:user)
             else
               Item.all.includes(:user)
             end
  end
end
