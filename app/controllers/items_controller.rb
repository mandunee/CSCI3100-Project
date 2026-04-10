class ItemsController < ApplicationController
  # Users can only see items (i.e. can't interact) before logging in
  before_action :authenticate_user!, except: [:show]
  before_action :set_item, only: [:edit, :update, :destroy]

  def index
    @items = current_user.items.order(created_at: :desc)

    if params[:query].present?
      @items = @items.search_by_keyword(params[:query])
    end
    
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
    @item.status = "available"

    if @item.save
      redirect_to @item, notice: "Item was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    attrs = item_params
    if attrs[:status] == "reserved" && @item.status != "reserved"
      attrs = attrs.merge(reserved_at: Time.current)
    elsif attrs[:status].present? && attrs[:status] != "reserved"
      attrs = attrs.merge(reserved_at: nil)
    end

    if @item.update(attrs)
      redirect_back fallback_location: @item, notice: "Item was successfully updated."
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
    params.require(:item).permit(:title, :description, :price, :state, :status, :latitude, :longitude)
  end
end
