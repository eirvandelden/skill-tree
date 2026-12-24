Rails.application.routes.draw do
  mount Appkit::Engine => "/"

  namespace :admin do
    root "dashboard#index"
    resources :users do
      resource :hiding, only: :destroy, controller: "hidings"
    end
    resources :references, only: :index do
      resource :import, only: :create, controller: "references/imports"
    end
    resources :passages, only: :index do
      resource :approval, only: :create, controller: "passages/approvals"
      resource :rejection, only: :create, controller: "passages/rejections"
    end
    resources :readings, only: :index
    resources :hidings, only: :index
  end

  root "home#index"
  resource :accessibility, only: %i[edit update]
  resources :activities, only: :show
  resources :exercises, only: :show
  resources :topics, only: :show
  resources :passages, only: :show do
    resource :successor, only: :show, controller: "passages/successors"
    resources :readings, only: :create
    resource :hiding, only: :create, controller: "hidings"
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
