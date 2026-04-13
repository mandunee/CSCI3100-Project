class ItemsController < ApplicationController
  SEARCH_QUERY_MAX_LENGTH = 100

  # Users can only see items (i.e. can't interact) before logging in
  before_action :authenticate_user!, except: [:show]
  before_action :set_item, only: [:edit, :update, :destroy, :delete_image]

  def index
    @items = current_user.items.order(created_at: :desc)
    query = normalized_query(params[:query])

    if query.present?
      @items = @items.search_by_keyword(query)
    end

    respond_to do |format|
      format.html
      format.turbo_stream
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

  LocationGeocoder.set_coordinates(@item)

  if @item.save
    redirect_to @item, notice: "Item was successfully created."
  else
    render :new, status: :unprocessable_content
  end
end

  def edit
  end

  def update
    if params[:item][:image_ids_to_purge].present?
      params[:item][:image_ids_to_purge].each do |image_id|
        image = @item.images.find_by(id: image_id)
        image.purge if image
      end
    end

    attrs = item_params
    if attrs[:status] == "reserved" && @item.status != "reserved"
      attrs = attrs.merge(reserved_at: Time.current)
    elsif attrs[:status].present? && attrs[:status] != "reserved"
      attrs = attrs.merge(reserved_at: nil)
    end

    if @item.update(attrs)
      redirect_back fallback_location: @item, notice: "Item was successfully updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @item.destroy
    redirect_to items_url, notice: "Item was successfully destroyed."
  end

  def delete_image
    @image = ActiveStorage::Attachment.find(params[:image_id])
    @image.purge
    redirect_to edit_item_path(@item), notice: "Photo was successfully deleted."
  end

  private

  def set_item
    @item = current_user.items.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to items_path, alert: "Item not found or you are not authorized to view it."
  end

  def item_params
  params.require(:item).permit(
    :title, :description, :price, :state, :status,
    :college_id, :pickup_location, :hostel_name,
    :location_is_public,   # <-- add this
    images: []
  )
end

  def normalized_query(raw_query)
    raw_query.to_s.strip.first(SEARCH_QUERY_MAX_LENGTH)
  end
end
