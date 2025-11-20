require "test_helper"

class GameEngineTest < ActiveSupport::TestCase
  def test_start_game_sets_hidden_dealer_card_and_player_hands
    deck = [
      card("10", "Spades"),
      card("6", "Hearts"),
      card("9", "Clubs"),
      card("7", "Diamonds"),
      card("5", "Clubs")
    ]

    engine = GameEngine.new(Game.new)
    game = engine.stub(:build_shuffled_deck, deck.dup) do
      engine.start!([ "Alice" ])
    end

    assert_equal 1, game.players.size
    assert_equal 2, game.players.first["hand"].size
    assert game.dealer_hand.first["hidden"]

    expected_remaining = deck.length - (GameEngine::INITIAL_HAND_SIZE * 2)
    assert_equal expected_remaining, game.deck.length
    assert_equal "player_turn", game.state
  end

  def test_hit_moves_player_to_bust_and_finishes_when_alone
    game = Game.create!(
      state: "player_turn",
      active_player_index: 0,
      players: [
        { "name" => "Alice", "hand" => [ card("10"), card("9") ], "status" => "playing", "result" => nil }
      ],
      dealer_hand: [ card("9", "Hearts", hidden: true), card("7", "Clubs") ],
      deck: [ card("5", "Diamonds"), card("9", "Spades") ]
    )

    GameEngine.hit!(game)
    game.reload

    player = game.players.first
    assert_equal "finished", game.state
    assert_equal "bust", player["result"]
    assert_equal 3, player["hand"].size
  end

  def test_dealer_draws_until_seventeen
    game = Game.create!(
      state: "dealer_turn",
      active_player_index: nil,
      players: [
        { "name" => "Alice", "hand" => [ card("10"), card("7") ], "status" => "stood", "result" => nil }
      ],
      dealer_hand: [ card("6", "Hearts"), card("5", "Clubs") ],
      deck: [ card("2", "Spades"), card("10", "Diamonds") ]
    )

    GameEngine.new(game).send(:play_dealer_turn!)
    game.reload

    assert_operator GameEngine.hand_value(game.dealer_hand), :>=, GameEngine::DEALER_STAND_THRESHOLD
    assert_equal "finished", game.state
  end

  def test_player_wins_when_dealer_busts
    game = Game.create!(
      state: "dealer_turn",
      active_player_index: nil,
      players: [
        { "name" => "Alice", "hand" => [ card("10"), card("7") ], "status" => "stood", "result" => nil }
      ],
      dealer_hand: [ card("9", "Hearts"), card("7", "Clubs") ],
      deck: [ card("10", "Spades") ]
    )

    GameEngine.new(game).send(:play_dealer_turn!)
    game.reload

    assert_equal "win", game.players.first["result"]
    assert_equal "finished", game.state
  end

  def test_double_draws_one_card_and_forces_stand
    game = Game.create!(
      state: "player_turn",
      active_player_index: 0,
      players: [
        { "name" => "Alice", "hand" => [ card("5"), card("6") ], "status" => "playing", "result" => nil, "doubled" => false }
      ],
      dealer_hand: [ card("9", "Hearts", hidden: true), card("7", "Clubs") ],
      deck: [ card("10", "Spades") ]
    )

    GameEngine.double!(game)
    game.reload

    player = game.players.first
    assert_equal 3, player["hand"].size
    assert player["doubled"]
    assert_includes %w[stood bust], player["status"]
  end

  def test_split_creates_two_hands_and_advances
    game = Game.create!(
      state: "player_turn",
      active_player_index: 0,
      players: [
        { "name" => "Alice", "hand" => [ card("8"), card("8") ], "status" => "playing", "result" => nil, "doubled" => false, "insured" => false }
      ],
      dealer_hand: [ card("9", "Hearts", hidden: true), card("7", "Clubs") ],
      deck: [ card("5", "Diamonds"), card("9", "Spades"), card("2", "Clubs"), card("3", "Hearts") ]
    )

    GameEngine.split!(game)
    game.reload

    assert_equal 2, game.players.size
    assert_equal "Alice (A)", game.players.first["name"]
    assert_equal "Alice (B)", game.players.second["name"]
    assert_equal 2, game.players.first["hand"].size
    assert_equal 2, game.players.second["hand"].size
  end

  def test_restart_removes_split_suffixes_from_player_names
    game = Game.create!(
      state: "player_turn",
      active_player_index: 0,
      players: [
        { "name" => "Alice", "hand" => [ card("8", "Spade"), card("8", "Hearts") ], "status" => "playing", "result" => nil, "doubled" => false, "insured" => false }
      ],
      dealer_hand: [ card("9", "Hearts", hidden: true), card("7", "Clubs") ],
      deck: [ card("5", "Diamonds"), card("9", "Spades"), card("2", "Clubs"), card("3", "Hearts") ]
    )

    GameEngine.split!(game)
    game.reload

    assert_equal 2, game.players.size
    assert_equal "Alice (A)", game.players.first["name"]
    assert_equal "Alice (B)", game.players.second["name"]
    assert_equal 2, game.players.first["hand"].size
    assert_equal 2, game.players.second["hand"].size

    GameEngine.restart!(game)
    game.reload

    assert_equal 1, game.players.size
    assert_equal "Alice", game.players.first["name"]
    assert_equal 2, game.players.first["hand"].size
  end

  def test_insurance_sets_flag_and_pays_on_dealer_blackjack
    game = Game.create!(
      state: "player_turn",
      active_player_index: 0,
      players: [
        { "name" => "Alice", "hand" => [ card("10"), card("9") ], "status" => "playing", "result" => nil, "insured" => false }
      ],
      dealer_hand: [ card("Ace", "Hearts", hidden: false), card("King", "Clubs") ],
      deck: []
    )

    GameEngine.insure!(game)
    GameEngine.new(game).send(:play_dealer_turn!)
    game.reload

    assert_equal "win", game.players.first["insurance_result"]
  end

  private

  def card(rank, suit = "Spades", hidden: false)
    { "rank" => rank, "suit" => suit, "hidden" => hidden }
  end
end
