class GameSession::GhostActionsController < GameSession::BaseController
  before_action :verify_ghost
  before_action :verify_action

  def create
    case params[:ghost_action]
    when Ghost::HAUNT
      @trap = ghost.haunt!(params[:tile])
    when Ghost::PLACE_BOMB
      @trap = ghost.place_bomb!(params[:tile])
    end
    @game_session.switch_turn!
  end

  private

  def verify_action
    render json: { error: "Invalid action" }, status: :bad_request unless params[:ghost_action].in?(Ghost::ACTIONS)
  end

  def verify_ghost
    render json: { error: "Not the ghost" }, status: :forbidden unless ghost?
  end

  def ghost
    @ghost ||= @game_session.ghost
  end
end
