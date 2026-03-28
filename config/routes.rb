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

    resource :welcome
    # Steps
    resource :global_settings, path: 'global-settings'
    resource :company_informations, path: 'company-informations'

    resource :vegetal_activities, path: 'vegetal-activities'

    resources :vegetal_activities, path: 'vegetal-activities'

    resource :activities do
      collection do
        get :varieties
        post :compute
      end
    end

    resource :telepac_file, path: 'telepac' do
      collection do
        post :upload
        get :map
      end
    end

    resource :cap_land_parcel_clusters, path: 'cap-land-parcel-clusters' do
      collection do
        post :compute
      end
    end

    resource :cap_land_parcels, path: 'cap-land-parcels' do
      collection do
        post :compute
      end
    end

    resource :cultivable_zones, path: 'cultivable-zones', only: %i[show new] do
      collection do
        post :create_many
      end
    end

    resources :cultivable_zones, path: 'cultivable-zones', only: :destroy

    resources :land_parcels, path: 'land-parcels', only: [:destroy] do
      member do
        post :split
      end
    end

    resource :buildings, only: %i[show new] do
      collection do
        post :create_many
      end
    end

    resources :buildings, only: %i[destroy]

    resource :building_divisions, path: 'building-divisions' do
      collection do
        post :compute
        post :switch_building
      end
    end

    resource :storages do
      collection do
        post :compute
      end
    end

    resource :workers do
      collection do
        post :compute
      end
    end

    resource :equipments do
      collection do
        post :compute
      end
    end

    resource :file_imports do
      collection do
        post :upload
      end
    end

    resource :validation do
      collection do
        post :run
        get :running
        get :run_progress
      end
    end

    resource :configurations do
      get :run_progress
    end
  end

  resource :hajimari, path: 'first-run', controller: :hajimari, only: [:show]
end
