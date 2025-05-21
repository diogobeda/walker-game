# == Schema Information
#
# Table name: game_sessions
#
#  id           :bigint           not null, primary key
#  active_turn  :string           default("walker")
#  board_bounds :geometry         not null, polygon, 0
#  board_size   :integer          not null
#  status       :string           default("pending")
#  winner       :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
class GameSession < ApplicationRecord
  DEFAULT_SIZE = 6

  validates :board_size, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 1 }

  before_validation :set_defaults, on: :create

  has_one :ghost, dependent: :destroy
  has_one :walker, dependent: :destroy
  has_many :traps, dependent: :destroy

  enum :status, %w[pending started finished].index_by(&:itself), default: :pending
  enum :winner, %w[ghost walker].index_by(&:itself), default: nil

  broadcasts_refreshes

  def ready_to_start?
    ghost.present? && walker.present?
  end

  def start!
    return false unless ready_to_start?
    super
  end

  def reset!
    return if pending?
    update!(active_turn: "walker", winner: nil, status: "started")
    ghost.reset!
    walker.reset!
  end

  def switch_turn!
    self.active_turn = active_turn == "walker" ? "ghost" : "walker"
    save!
  end

  def walker_turn?
    active_turn == "walker"
  end

  def ghost_turn?
    active_turn == "ghost"
  end

  def out_of_bounds?(polygon)
    result = ActiveRecord::Base.connection.execute(
      "SELECT ST_Within(ST_GeomFromText('#{polygon}'), ST_GeomFromText('#{board_bounds}'))"
    )
    !result.first["st_within"]
  end

  def light_position
    "POLYGON((5 5, 6 5, 6 6, 5 6, 5 5))"
  end

  private

  def boundary
    @boundary ||= board_bounds.boundary
  end

  def set_defaults
    self.active_turn ||= "walker"
    self.board_bounds ||= "POLYGON((0 0, #{board_size} 0, #{board_size} #{board_size}, 0 #{board_size}, 0 0))"
  end
end
