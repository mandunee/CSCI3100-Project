Rails.application.routes.draw do
  devise_for :users
  resources :items

  resources :chat_rooms, only: [:show, :index, :create, :destroy] do
    collection do
      get :unread_snapshot
    end

    member do
      patch :mark_read
    end

    resources :messages, only: [:create]
  end

  root "home#index"
end