require "test_helper"

class GamesControllerTest < ActionDispatch::IntegrationTest
  def test_creates_game_and_redirects_to_show
    post games_url, params: { game: { player_name: "Alice" } }

    game = Game.order(created_at: :desc).first
    assert_redirected_to game_url(game)
    assert_equal "Alice", game.players.first["name"]
  end

  def test_hit_endpoint_marks_player_bust
    game = Game.create!(
      state: "player_turn",
      active_player_index: 0,
      players: [
        { "name" => "Alice", "hand" => [card("10"), card("9")], "status" => "playing", "result" => nil }
      ],
      dealer_hand: [card("9", "Hearts", hidden: true), card("7", "Clubs")],
      deck: [card("5", "Diamonds"), card("9", "Spades")]
    )

    post hit_game_url(game)
    assert_redirected_to game_url(game)
    game.reload

    assert_equal "bust", game.players.first["result"]
    assert_equal "finished", game.state
  end

  def test_stand_endpoint_triggers_dealer_turn
    game = Game.create!(
      state: "player_turn",
      active_player_index: 0,
      players: [
        { "name" => "Alice", "hand" => [card("10"), card("9")], "status" => "playing", "result" => nil }
      ],
      dealer_hand: [card("9", "Hearts", hidden: true), card("7", "Clubs")],
      deck: [card("10", "Spades")]
    )

    post stand_game_url(game)
    assert_redirected_to game_url(game)
    game.reload

    assert_equal "win", game.players.first["result"]
    assert_equal "finished", game.state
  end

  def test_split_endpoint_creates_two_hands
    game = Game.create!(
      state: "player_turn",
      active_player_index: 0,
      players: [
        { "name" => "Alice", "hand" => [card("8"), card("8")], "status" => "playing", "result" => nil }
      ],
      dealer_hand: [card("9", "Hearts", hidden: true), card("7", "Clubs")],
      deck: [card("5", "Diamonds"), card("9", "Spades"), card("2", "Clubs")]
    )

    post split_game_url(game)
    assert_redirected_to game_url(game)
    game.reload

    assert_equal 2, game.players.size
  end

  private

  def card(rank, suit = "Spades", hidden: false)
    { "rank" => rank, "suit" => suit, "hidden" => hidden }
  end
end
