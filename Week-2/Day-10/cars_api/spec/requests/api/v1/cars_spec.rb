require "rails_helper"

RSpec.describe "Api::V1::Cars", type: :request do
  let(:dealer) { create(:dealer, name: "Marina Motors", city: "Dubai") }

  def json
    response.parsed_body
  end

  describe "GET /api/v1/cars" do
    it "returns cars with their dealer and the page metadata" do
      create_list(:car, 3, dealer: dealer)

      get "/api/v1/cars"

      expect(response).to have_http_status(:ok)
      expect(json["data"].size).to eq(3)
      expect(json["data"].first["dealer"]).to eq("id" => dealer.id, "name" => "Marina Motors", "city" => "Dubai")
      expect(json["meta"]).to eq("page" => 1, "per_page" => 25, "total_count" => 3, "total_pages" => 1)
    end

    it "returns only the fields in the serializer" do
      create(:car, dealer: dealer)

      get "/api/v1/cars"

      expect(json["data"].first.keys).to contain_exactly("id", "make", "year", "price_cents", "vin", "sold_at", "dealer")
    end

    it "paginates with page and per_page" do
      create_list(:car, 5, dealer: dealer)

      get "/api/v1/cars", params: { page: 2, per_page: 2 }
      expect(json["data"].size).to eq(2)
      expect(json["meta"]).to eq("page" => 2, "per_page" => 2, "total_count" => 5, "total_pages" => 3)

      get "/api/v1/cars", params: { page: 3, per_page: 2 }
      expect(json["data"].size).to eq(1)
    end

    it "caps per_page at 100" do
      get "/api/v1/cars", params: { per_page: 1000 }

      expect(json["meta"]["per_page"]).to eq(100)
    end

    it "leaves sold cars out" do
      create(:car, dealer: dealer)
      create(:car, :sold, dealer: dealer)

      get "/api/v1/cars"

      expect(json["meta"]["total_count"]).to eq(1)
    end

    it "filters by make and maximum price" do
      create(:car, dealer: dealer, make: "Kia",    price_cents: 1_000_000)
      create(:car, dealer: dealer, make: "Toyota", price_cents: 1_000_000)
      create(:car, dealer: dealer, make: "Toyota", price_cents: 3_000_000)

      get "/api/v1/cars", params: { make: "Toyota", max_price_cents: 2_000_000 }

      expect(json["data"].map { |c| [c["make"], c["price_cents"]] }).to eq([["Toyota", 1_000_000]])
    end

    it "loads the dealers in one query, not one per car" do
      create_list(:car, 5, dealer: create(:dealer))
      dealer_queries = []
      counter = ->(*, payload) { dealer_queries << payload[:sql] if payload[:sql].include?('FROM "dealers"') }

      ActiveSupport::Notifications.subscribed(counter, "sql.active_record") { get "/api/v1/cars" }

      expect(dealer_queries.size).to eq(1)
    end

    it "returns 400 for a non-numeric max_price_cents" do
      get "/api/v1/cars", params: { max_price_cents: "abc" }

      expect(response).to have_http_status(:bad_request)
      expect(json["error"]["code"]).to eq("bad_request")
    end
  end

  describe "GET /api/v1/dealers/:dealer_id/cars" do
    it "returns only that dealer's cars" do
      create(:car, dealer: dealer)
      create(:car, dealer: create(:dealer))

      get "/api/v1/dealers/#{dealer.id}/cars"

      expect(json["data"].map { |c| c["dealer"]["id"] }).to eq([dealer.id])
    end

    it "returns 404 for an unknown dealer" do
      get "/api/v1/dealers/0/cars"

      expect(response).to have_http_status(:not_found)
      expect(json["error"]["message"]).to eq("Dealer not found")
    end
  end

  describe "GET /api/v1/cars/:id" do
    it "returns the car with its dealer" do
      car = create(:car, dealer: dealer, make: "Kia", year: 2022)

      get "/api/v1/cars/#{car.id}"

      expect(response).to have_http_status(:ok)
      expect(json["data"]).to include("id" => car.id, "make" => "Kia", "year" => 2022)
      expect(json["data"]["dealer"]["name"]).to eq("Marina Motors")
    end

    it "returns 404 in the standard error format when the car does not exist" do
      get "/api/v1/cars/0"

      expect(response).to have_http_status(:not_found)
      expect(json).to eq("error" => { "code" => "not_found", "message" => "Car not found", "details" => {} })
    end
  end

  describe "POST /api/v1/cars" do
    let(:valid_params) { { car: { dealer_id: dealer.id, make: "Toyota", year: 2021, price_cents: 1_850_000 } } }

    it "creates a car and returns 201 with its JSON" do
      expect { post "/api/v1/cars", params: valid_params, as: :json }.to change(Car, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json["data"]).to include("make" => "Toyota", "year" => 2021, "price_cents" => 1_850_000)
      expect(json["data"]["dealer"]["id"]).to eq(dealer.id)
    end

    it "ignores fields that are not permitted" do
      post "/api/v1/cars", params: { car: valid_params[:car].merge(id: 999, sold_at: 1.day.ago) }, as: :json

      expect(response).to have_http_status(:created)
      expect(json["data"]["id"]).not_to eq(999)
      expect(json["data"]["sold_at"]).to be_nil
    end

    it "returns 422 with field errors when the car is invalid" do
      post "/api/v1/cars", params: { car: { dealer_id: dealer.id, make: "", year: 1800, price_cents: -5 } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(json["error"]["code"]).to eq("validation_failed")
      expect(json["error"]["details"].keys).to contain_exactly("make", "year", "price_cents")
    end

    it "returns 422 when the dealer does not exist" do
      post "/api/v1/cars", params: { car: valid_params[:car].merge(dealer_id: 0) }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(json["error"]["details"]).to eq("dealer" => ["must exist"])
    end

    it "does not save anything when the car is invalid" do
      expect { post "/api/v1/cars", params: { car: { dealer_id: dealer.id, make: "" } }, as: :json }.not_to change(Car, :count)
    end

    it "returns 400 when the car key is missing" do
      post "/api/v1/cars", params: {}, as: :json

      expect(response).to have_http_status(:bad_request)
    end
  end
end
