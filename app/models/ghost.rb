# == Schema Information
#
# Table name: ghosts
#
#  id              :bigint           not null, primary key
#  haunt_count     :integer          default(0), not null
#  trap_count      :integer          default(0), not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  game_session_id :bigint           not null
#
# Indexes
#
#  index_ghosts_on_game_session_id  (game_session_id)
#
# Foreign Keys
#
#  fk_rails_...  (game_session_id => game_sessions.id)
#
class Ghost < ApplicationRecord
  MAX_HAUNTS = 3
  MAX_TRAPS = 2

  ACTIONS = [
    HAUNT = "haunt",
    PLACE_BOMB = "place_bomb"
  ].freeze

  belongs_to :game_session

  validates :haunt_count, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: MAX_HAUNTS }
  validates :trap_count, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: MAX_TRAPS }

  # broadcasts_refreshes_to :game_session

  def haunt!(tile)
    position = tile_to_polygon(tile)
    return false if game_session.out_of_bounds?(position)

    update!(haunt_count: haunt_count + 1)
    game_session.traps.create(trap_type: :haunt, position: position)
  end

  def place_bomb!(tile)
    position = tile_to_polygon(tile)
    return false if game_session.out_of_bounds?(position)

    update!(trap_count: trap_count + 1)
    game_session.traps.create(trap_type: :bomb, position: position)
  end

  def reset!
    update!(haunt_count: 0, trap_count: 0)
    game_session.traps.destroy_all
  end

  def haunts_left
    MAX_HAUNTS - haunt_count
  end

  def traps_left
    MAX_TRAPS - trap_count
  end

  private

  def tile_to_polygon(tile)
    _, x, y = tile.split("-")
    ActiveRecord::Base.connection.execute(
      "SELECT ST_AsText(ST_Square(1::float, #{x}, #{y}));"
    ).first["st_astext"]
  end
end
