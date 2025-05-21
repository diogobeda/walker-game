class GameSession::BaseController < ApplicationController
  before_action :set_game_session

  private

  def set_game_session
    @game_session = GameSession.find_signed(params[:game_session_id])
    redirect_to root_path, alert: "Game session not found." unless @game_session
  end

  def walker?
    session[:walker_id].present? && @game_session.walker == Walker.find_signed(session[:walker_id])
  end

  def ghost?
    session[:ghost_id].present? && @game_session.ghost == Ghost.find_signed(session[:ghost_id])
  end
end
