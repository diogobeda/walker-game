# == Schema Information
#
# Table name: walkers
#
#  id                :bigint           not null, primary key
#  disarm_bomb_count :integer          default(0), not null
#  faith_remaining   :integer          default(2), not null
#  position          :geometry         not null, polygon, 0
#  pray_count        :integer          default(0), not null
#  step_count        :integer          default(0), not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  game_session_id   :bigint           not null
#
# Indexes
#
#  index_walkers_on_game_session_id  (game_session_id)
#
# Foreign Keys
#
#  fk_rails_...  (game_session_id => game_sessions.id)
#
class Walker < ApplicationRecord
  class Walker::MovementOutOfBoundsError < StandardError; end

  MAX_PRAY = 5
  MAX_DISARM_BOMB = 5
  ACTIONS = [
    WALK = "walk",
    PRAY = "pray",
    DISARM_BOMB = "disarm_bomb"
  ].freeze
  DEFAULT_POSITION = "POLYGON((0 0, 1 0, 1 1, 0 1, 0 0))"

  belongs_to :game_session

  before_validation :set_defaults, on: :create

  validates :position, presence: true
  validates :step_count, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :pray_count, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: MAX_PRAY }
  validates :disarm_bomb_count, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: MAX_DISARM_BOMB }

  broadcasts_refreshes_to :game_session

  def walk!(direction)
    # Generate new polygon
    translate_coords = case direction
    when "up"
      "0, -1"
    when "down"
      "0, 1"
    when "left"
      "-1, 0"
    when "right"
      "1, 0"
    end

    new_position = ActiveRecord::Base.connection.execute(
      "SELECT ST_AsText(ST_Translate(ST_GeomFromText('#{position}'), #{translate_coords}))"
    ).first["st_astext"]
    raise Walker::MovementOutOfBoundsError if game_session.out_of_bounds?(new_position)

    self.position = new_position
    self.step_count += 1
    save!

    check_for_traps!
    check_for_light!
  end

  def check_for_traps!
    trap_on_tile = game_session.traps.exactly_on(position).first
    return unless trap_on_tile

    case trap_on_tile.trap_type
    when "haunt"
      lose_faith!(trap_on_tile)
    when "bomb"
      die!(trap_on_tile)
    end
  end

  def check_for_light!
    win! if reached_light?
  end

  def lose_faith!(trap)
    value = self.faith_remaining - 1
    trap.destroy

    if value <= 0
      die!(trap)
    else
      update!(faith_remaining: value)
      broadcast_render_to "walker_#{id}", partial: "walkers/lose_faith", locals: { walker: self }
    end
  end

  def die!(trap)
    trap.destroy
    game_session.finished!
    game_session.update!(winner: "ghost")
    broadcast_render_to "walker_#{id}", partial: "walkers/die", locals: { trap: }
    broadcast_render_to "ghost_#{id}", partial: "ghosts/win", locals: { trap: }
  end

  def win!
    game_session.finished!
    game_session.update!(winner: "walker")
  end

  def pray!
    update!(pray_count: pray_count + 1)
    haunts_nearby.destroy_all
  end

  def disarm_bomb!
    update!(disarm_bomb_count: disarm_bomb_count + 1)
    bombs_nearby.destroy_all
  end

  def reset!
    update!(
      step_count: 0,
      pray_count: 0,
      disarm_bomb_count: 0,
      faith_remaining: 2,
      position: DEFAULT_POSITION
    )
  end

  def tile_id
    "tile-#{start_point.x.to_i}-#{start_point.y.to_i}"
  end

  def start_point
    @start_point ||= boundary.start_point
  end

  def boundary
    @boundary ||= position.boundary
  end

  def haunts_nearby
    game_session.traps.haunt.intersects(position)
  end

  def bombs_nearby
    game_session.traps.bomb.intersects(position)
  end

  private

  def reached_light?
    ActiveRecord::Base.connection.execute(
      "SELECT ST_Equals(ST_GeomFromText('#{position}'), ST_GeomFromText('#{game_session.light_position}'))"
    ).first["st_equals"]
  end

  def stepped_on_haunt?
    game_session.traps.haunt.exactly_on(position).exists?
  end

  def stepped_on_bomb?
    game_session.traps.bomb.exactly_on(position).exists?
  end

  def set_defaults
    self.position ||= DEFAULT_POSITION
  end
end
