class ApiController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound,       with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid,        with: :render_invalid
  rescue_from ActionController::ParameterMissing, with: :render_bad_request
  rescue_from ActionController::BadRequest,       with: :render_bad_request

  private

  def render_not_found(error)
    render_error(:not_found, "not_found", "#{error.model || 'Record'} not found")
  end

  def render_invalid(error)
    render_error(:unprocessable_entity, "validation_failed", "Validation failed",
                 details: error.record.errors.to_hash)
  end

  def render_bad_request(error)
    render_error(:bad_request, "bad_request", error.message)
  end

  def render_error(status, code, message, details: {})
    render json: { error: { code: code, message: message, details: details } }, status: status
  end
end
