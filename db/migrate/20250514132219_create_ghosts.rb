class CreateGhosts < ActiveRecord::Migration[8.0]
  def change
    create_table :ghosts do |t|
      t.integer :trap_count, null: false, default: 0
      t.integer :haunt_count, null: false, default: 0
      t.references :game_session, null: false, foreign_key: true
      t.timestamps
    end
  end
end
