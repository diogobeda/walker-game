class GameSession::WalkerActionsController < GameSession::BaseController
  before_action :verify_walker
  before_action :verify_action

  def create
    case params[:walker_action]
    when Walker::WALK
      walker.walk!(params[:direction])
    when Walker::PRAY
      @traps_destroyed = walker.pray!
    when Walker::DISARM_BOMB
      @bombs_destroyed = walker.disarm_bomb!
    end
    @game_session.switch_turn!
  rescue Walker::MovementOutOfBoundsError
    render json: { error: "Movement out of bounds" }, status: :unprocessable_entity
  end

  private

  def verify_action
    render json: { error: "Invalid action" }, status: :bad_request unless params[:walker_action].in?(Walker::ACTIONS)
  end

  def verify_walker
    render json: { error: "Not the walker" }, status: :forbidden unless walker?
  end

  def walker
    @walker ||= @game_session.walker
  end
end
