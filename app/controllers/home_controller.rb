class HomeController < ApplicationController
  def index
    puts "search: #{params[:query].inspect}"
    
    if params[:query].present?
      @items = Item.search_by_keyword(params[:query]).includes(:user)

      dictionary = Item.pluck(:title)
                       .map(&:downcase)
                       .flat_map(&:split)
                       .map { |w| w.gsub(/[^a-z]/, '') }
                       .reject(&:blank?)
                       .uniq
                       
      spell_checker = DidYouMean::SpellChecker.new(dictionary: dictionary)
      corrections = spell_checker.correct(params[:query].downcase)

      if corrections.any? && corrections.first != params[:query].downcase
        @suggestion = corrections.first
      end
    else
      @items = Item.all.includes(:user)
    end
  end
end