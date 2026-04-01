Rails.application.routes.draw do
  devise_for :users
  
  resources :chat_rooms, only: [:show, :index, :create] do
    resources :messages, only: [:create]
  end

  root "home#index"
end