class CreateWalkers < ActiveRecord::Migration[8.0]
  def change
    create_table :walkers do |t|
      t.st_polygon :position, null: false
      t.integer :step_count, null: false, default: 0
      t.integer :pray_count, null: false, default: 0
      t.integer :disarm_bomb_count, null: false, default: 0
      t.integer :faith_remaining, null: false, default: 2
      t.references :game_session, null: false, foreign_key: true
      t.timestamps
    end
  end
end
