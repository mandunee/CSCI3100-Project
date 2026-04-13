Rails.application.routes.draw do
  devise_for :users
  resources :items do
    member do
      delete 'delete_image/:image_id', action: :delete_image, as: :delete_image
    end
  end

  resources :chat_rooms, only: [:show, :index, :create, :destroy] do
    collection do
      get :unread_snapshot
    end

    member do
      patch :mark_read
      patch :reserve_item
      patch :release_item
      patch :mark_sold
    end

    resources :messages, only: [:create]
  end
  get "autocomplete", to: "home#autocomplete"
  root "home#index"
end