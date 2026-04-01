class ItemsController < ApplicationController
  # Users can only see items (i.e. can't interact) before logging in
  before_action :authenticate_user!, except: [:show]
  before_action :set_item, only: [:edit, :update, :destroy]

  include PgSearch::Model
  pg_search_scope :search_by_keyword, against: [:title, :description], using: {
    tsearch: {prefix: true},
    trigram: {threshold: 0.1}
  }

  def index
    @items = current_user.items.order(created_at: :desc)
  end

  def show
    @item = Item.find(params[:id])
  end

  def new
    @item = current_user.items.build
  end

  def create
    @item = current_user.items.build(item_params)
    @item.college = current_user.college

    if @item.save
      redirect_to @item, notice: "Item was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @item.update(item_params)
      redirect_to @item, notice: "Item was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @item.destroy
    redirect_to items_url, notice: "Item was successfully destroyed."
  end

  private

  def set_item
    @item = current_user.items.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to items_path, alert: "Item not found or you are not authorized to view it."
  end

  def item_params
    params.require(:item).permit(:title, :description, :price, :state, :latitude, :longitude)
  end
end
