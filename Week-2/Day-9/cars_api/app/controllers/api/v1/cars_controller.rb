module Api
  module V1
    class CarsController < ApiController
      def index
        dealer = Dealer.find(params[:dealer_id])

        cars = dealer.cars.available
        cars = cars.where(make: params[:make]) if params[:make].present?
        cars = cars.cheaper_than(max_price_cents) if params[:max_price_cents].present?

        render json: cars.order(:price_cents, :id)
      end

      private

      def max_price_cents
        Integer(params[:max_price_cents], exception: false) ||
          raise(ActionController::BadRequest, "max_price_cents must be a whole number")
      end
    end
  end
end
