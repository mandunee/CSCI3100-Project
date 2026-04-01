Rails.application.routes.draw do
  devise_for :users
  
  resources :chat_rooms, only: [:show, :index, :create, :destroy] do
    resources :messages, only: [:create]
  end

  root "home#index"
end