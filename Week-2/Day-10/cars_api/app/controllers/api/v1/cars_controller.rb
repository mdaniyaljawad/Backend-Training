module Api
  module V1
    class CarsController < ApiController
      DEFAULT_PER_PAGE = 25
      MAX_PER_PAGE = 100

      def index
        cars = params[:dealer_id] ? Dealer.find(params[:dealer_id]).cars : Car.all
        cars = cars.available.includes(:dealer)
        cars = cars.where(make: params[:make]) if params[:make].present?
        cars = cars.cheaper_than(max_price_cents) if params[:max_price_cents].present?
        cars = cars.order(:price_cents, :id)

        per_page = params.fetch(:per_page, DEFAULT_PER_PAGE).to_i.clamp(1, MAX_PER_PAGE)
        page     = [params.fetch(:page, 1).to_i, 1].max
        total    = cars.count

        render json: {
          data: CarSerializer.new(cars.offset((page - 1) * per_page).limit(per_page)).serializable_hash,
          meta: { page: page, per_page: per_page, total_count: total, total_pages: (total / per_page.to_f).ceil }
        }
      end

      def show
        car = Car.includes(:dealer).find(params[:id])
        render json: { data: CarSerializer.new(car).serializable_hash }
      end

      def create
        car = Car.create!(car_params)
        render json: { data: CarSerializer.new(car).serializable_hash }, status: :created
      end

      private

      def car_params
        params.expect(car: [:dealer_id, :make, :year, :price_cents, :vin])
      end

      def max_price_cents
        Integer(params[:max_price_cents], exception: false) ||
          raise(ActionController::BadRequest, "max_price_cents must be a whole number")
      end
    end
  end
end
