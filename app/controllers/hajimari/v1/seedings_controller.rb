module Hajimari
  module V1
    #
    class SeedingsController < Api::V1::BaseController
      skip_before_action :authenticate_api_user!

      # Create the very first user
      def create
        if ENV['FIRST_INITIALIZATION_TOKEN'] == params[:token]
          if User.any?
            render status: :gone, json: { message: 'Already done' }
          elsif params[:email] && params[:password] && params[:first_name] && params[:last_name]
            User.create!(params.permit(:email, :password, :first_name, :last_name).merge(administrator: true))
            render status: :ok, json: { message: 'Seeded' }
          else
            render status: :unprocessable_entity, json: { message: 'Missing parameters' }
          end
        else
          render status: :forbidden, json: { message: 'Invalid token' }
        end
      end
    end
  end
end
