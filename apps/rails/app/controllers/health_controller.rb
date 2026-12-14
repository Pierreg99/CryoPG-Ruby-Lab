class HealthController < ActionController::API
  def show
    render json: CryoPG::API.health
  end
  def turbo
    render plain: '<turbo-stream action="replace" target="status"><template><p id="status">Ruby Lab online</p></template></turbo-stream>', content_type: "text/vnd.turbo-stream.html"
  end
end
