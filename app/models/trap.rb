# == Schema Information
#
# Table name: traps
#
#  id              :bigint           not null, primary key
#  position        :geometry         not null, polygon, 0
#  trap_type       :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  game_session_id :bigint           not null
#
# Indexes
#
#  index_traps_on_game_session_id  (game_session_id)
#
# Foreign Keys
#
#  fk_rails_...  (game_session_id => game_sessions.id)
#
class Trap < ApplicationRecord
  belongs_to :game_session

  enum :trap_type, %w[haunt bomb].index_by(&:itself), validate: true

  scope :intersects, ->(polygon) {
    where("ST_Intersects(position, ?)", polygon)
  }
  scope :exactly_on, ->(polygon) {
    where("ST_Equals(position, ?)", polygon)
  }

  broadcasts_refreshes_to :game_session

  def tile_id
    "tile-#{boundary.start_point.x.to_i}-#{boundary.start_point.y.to_i}"
  end

  def start_point
    @start_point ||= boundary.start_point
  end

  def boundary
    @boundary ||= position.boundary
  end
end
