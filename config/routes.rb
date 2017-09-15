Rails.application.routes.draw do

  scope module: :hajimari do
    get 'first-run', to: 'application#show'
  end

  namespace :hajimari, path: 'first-run' do
    namespace :v1 do
      post :seed, to: 'seedings#create'
    end

    resource :welcome

    # Steps
    resource :global_settings, path: 'global-settings'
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

    resource :cultivable_zones, path: 'cultivable-zones' do
      collection do
        post :compute
      end
    end

    resource :buildings do
      collection do
        post :compute
      end
    end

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
end
