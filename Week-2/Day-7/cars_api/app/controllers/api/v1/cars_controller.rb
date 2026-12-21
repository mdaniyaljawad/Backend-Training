module Api
  module V1
    class CarsController < ApiController
      before_action :set_car, only: %i[show update destroy]

      def index
        render json: Car.order(:id)
      end

      def show
        render json: @car
      end

      def create
        car = Car.create!(car_params)
        render json: car, status: :created
      end

      def update
        @car.update!(car_params)
        render json: @car
      end

      def destroy
        @car.destroy!
        head :no_content
      end

      private

      def set_car
        @car = Car.find(params[:id])
      end

      def car_params
        params.expect(car: [:make, :model, :year, :price_cents])
      end
    end
  end
end
