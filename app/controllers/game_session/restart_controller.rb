class GameSession::RestartController < GameSession::BaseController
  def create
    @game_session.reset!
    redirect_to game_session_path(@game_session.signed_id)
  end
end
