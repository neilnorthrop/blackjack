class GamesController < ApplicationController
  before_action :set_game, only: %i[show hit stand double split insurance restart]
  before_action :set_action_permissions, only: :show

  def index
    @games = Game.order(created_at: :desc)
  end

  def new
    @game = Game.new
  end

  def create
    @game = GameEngine.start_game!(player_names: player_names_params)
    redirect_to @game, notice: "Game started!"
  rescue StandardError => e
    @game = Game.new
    flash.now[:alert] = e.message
    render :new, status: :unprocessable_entity
  end

  def show
  end

  def hit
    GameEngine.hit!(@game)
    redirect_to @game
  rescue StandardError => e
    redirect_to @game, alert: e.message
  end

  def stand
    GameEngine.stand!(@game)
    redirect_to @game
  rescue StandardError => e
    redirect_to @game, alert: e.message
  end

  def restart
    GameEngine.restart!(@game)
    redirect_to @game, notice: "New game started."
  rescue StandardError => e
    redirect_to @game, alert: e.message
  end

  def double
    GameEngine.double!(@game)
    redirect_to @game
  rescue StandardError => e
    redirect_to @game, alert: e.message
  end

  def split
    GameEngine.split!(@game)
    redirect_to @game
  rescue StandardError => e
    redirect_to @game, alert: e.message
  end

  def insurance
    GameEngine.insure!(@game)
    redirect_to @game
  rescue StandardError => e
    redirect_to @game, alert: e.message
  end

  private

  def player_names_params
    base_name = params.dig(:game, :player_name)
    additional = params[:player_names]
    Array.wrap(base_name) + Array.wrap(additional)
  end

  def set_game
    @game = Game.find(params[:id])
  end

  def set_action_permissions
    @action_permissions = GameEngine.action_permissions(@game)
  end
end
