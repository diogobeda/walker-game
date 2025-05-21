class GameSessionsController < ApplicationController
  helper_method :walker?, :ghost?
  before_action :set_game_session, only: [ :show ]

  def new
  end

  def create
    @game_session = GameSession.new(game_session_params)
    if @game_session.save
      setup_walker
      redirect_to game_session_path(@game_session.signed_id)
    else
      render :new
    end
  end

  def show
    @walker = @game_session.walker
    return if walker?

    if ghost?
      @ghost = @game_session.ghost
    else
      setup_ghost
      @game_session.started!
    end
  end

  private

  def walker?
    session[:walker_id].present? && @game_session&.walker == Walker.find_signed(session[:walker_id])
  end

  def ghost?
    session[:ghost_id].present? && @game_session&.ghost == Ghost.find_signed(session[:ghost_id])
  end

  def setup_walker
    @walker = @game_session.create_walker!
    session[:walker_id] = @walker.signed_id
  end

  def setup_ghost
    @ghost = @game_session.create_ghost!
    session[:ghost_id] = @ghost.signed_id
  end

  def game_session_params
    params.require(:game_session).permit(:board_size)
  end

  def set_game_session
    @game_session = GameSession.find_signed(params[:id])
  end
end
