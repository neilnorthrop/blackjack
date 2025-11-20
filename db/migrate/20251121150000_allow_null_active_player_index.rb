class AllowNullActivePlayerIndex < ActiveRecord::Migration[8.1]
  def change
    change_column_null :games, :active_player_index, true
    change_column_default :games, :active_player_index, from: 0, to: nil
  end
end
