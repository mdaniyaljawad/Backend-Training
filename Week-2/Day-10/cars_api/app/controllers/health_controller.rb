class HealthController < ApplicationController
  def show
    database = ActiveRecord::Base.connection.select_value("SELECT 1") == 1
    render json: { status: "ok", database: database ? "up" : "down" }
  end
end
