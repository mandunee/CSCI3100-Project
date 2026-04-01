class ItemsController < ApplicationController
  # Users can only see items (i.e. can't interact) before logging in
  before_action :authenticate_user!, except: [:index, :show]

  def index
    if user_signed_in? && current_user.college_id.present?
      # items within the college
      @local_items = Item.where(college_id: current_user.college_id).order(created_at: :desc)
      # items outside the college
      @other_items = Item.where.not(college_id: current_user.college_id).order(created_at: :desc)
    else 
      @local_items = Item.none
      @other_items = Item.all.order(created_at: :desc)
    end
  end

  def show
    @item = Item.find(params[:id])
  end
end
