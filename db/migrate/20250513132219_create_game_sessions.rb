class CreateGameSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :game_sessions do |t|
      t.integer :board_size, null: false
      t.st_polygon :board_bounds, null: false
      t.string :active_turn, default: 'walker'
      t.string :status, default: 'pending'
      t.string :winner
      t.timestamps
    end
  end
end
