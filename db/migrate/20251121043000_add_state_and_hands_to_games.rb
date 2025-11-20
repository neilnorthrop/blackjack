class AddStateAndHandsToGames < ActiveRecord::Migration[8.1]
  def change
    change_table :games, bulk: true do |t|
      t.string :state, null: false, default: "player_turn"
      t.integer :active_player_index, null: false, default: 0
      t.jsonb :players, null: false, default: []
      t.jsonb :dealer_hand, null: false, default: []
      t.jsonb :deck, null: false, default: []
      t.string :result_summary
    end
  end
end
