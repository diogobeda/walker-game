class CreateTraps < ActiveRecord::Migration[8.0]
  def change
    create_table :traps do |t|
      t.string :trap_type, null: false
      t.st_polygon :position, null: false
      t.references :game_session, null: false, foreign_key: true
      t.timestamps
    end
  end
end
