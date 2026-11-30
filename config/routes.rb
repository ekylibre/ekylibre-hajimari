# frozen_string_literal: true

Rails.application.routes.draw do
  namespace :hajimari, path: 'first-run' do
    get :go, to: 'welcomes#go'

    namespace :v1 do
      post :seed, to: 'seedings#create'
    end

    namespace :map do
      resources :registered_graphic_parcels, only: [:index]
      resources :registered_cadastral_buildings, only: [:index]
    end

    resource :welcome, only: %i[show edit update]
    # Steps
    resource :company_informations, path: 'company-informations', only: %i[show edit update]

    resource :vegetal_activities, path: 'vegetal-activities', only: %i[show new create]

    resource :activities, only: %i[show edit destroy] do
      collection do
        get :varieties
        post :compute
      end
    end

    resource :telepac_file, path: 'telepac', only: %i[show edit update destroy]

    # The cap_land_parcel_clusters, cap_land_parcels and storages steps are
    # disabled (not in StepController::STEPS, and broken before 5.0): no routes

    resource :cultivable_zones, path: 'cultivable-zones', only: %i[show new] do
      collection do
        post :create_many
      end
    end

    resources :cultivable_zones, path: 'cultivable-zones', only: :destroy

    resources :land_parcels, path: 'land-parcels', only: [:destroy] do
      member do
        post :split
        get :split_preview
      end
    end

    resource :buildings, only: %i[show new] do
      collection do
        post :create_many
      end
    end

    resources :buildings, only: %i[destroy]

    resource :building_divisions, path: 'building-divisions', only: %i[show edit update] do
      collection do
        post :compute
        post :switch_building
      end
    end

    resource :workers, only: %i[show edit update destroy] do
      collection do
        post :compute
      end
    end

    resource :equipments, only: %i[show edit update destroy] do
      collection do
        post :compute
      end
    end

    resource :validation, only: %i[show destroy] do
      collection do
        post :run
      end
    end

    resource :configurations, only: %i[show] do
      get :run_progress
    end
  end

  resource :hajimari, path: 'first-run', controller: :hajimari, only: [:show]
end
