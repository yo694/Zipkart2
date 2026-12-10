Rails.application.routes.draw do
  namespace :admin do
    resources :users, only: [:index]
    resources :vendors, only: [:index]
    root 'home#index'
  end
  devise_for :admins , skip: [:registrations]
  get 'home/home'
  devise_for :users
  resources :vendors, only: [:new , :create ,:show, :edit, :update]
  resources :products do
    delete :remove_image, on: :member
  end
  
  resources :carts, only: [:show, :edit, :update, :destroy] do
    member do
      get :checkout
    end
  end
  
  resources :cart_items, only: [:create]
  resources :orders, only: [:create, :index, :show]
  resources :feedbacks
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  get "vendor", to: "vendors#home", as: :vendor_home
  # Defines the root path route ("/")
  # root "posts#index"
  root "home#home"
  get "vendor_documents/:id", to: "vendor_documents#show", as: :vendor_document
  get "vendor_documents/:id/preview",to: "vendor_documents#preview",as: :vendor_document_preview

  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end
  get "products/:product_id/images/:id",
  to: "product_images#show",
  as: :product_image

  post "/rails/active_storage/direct_uploads",
  to: "active_storage/direct_uploads#create",
  as: :rails_direct_uploads

  put "/rails/active_storage/disk/:encoded_token",
  to: "active_storage/disk#update",
  as: :update_rails_disk_service

  namespace :api do
    namespace :v1 do
      post "login", to: "auth#login"
      resources :products, only: [:index, :show, :create, :update, :destroy]
    end
  end

end
