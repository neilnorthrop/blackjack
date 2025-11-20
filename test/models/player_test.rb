require_relative "../test_helper"

class PlayerTest < ActiveSupport::TestCase
  test "player initializes with a name and empty hand" do
    player = Player.new("Alice")
    assert_equal "Alice", player.name
    assert_empty player.hand
  end

  test "player can receive cards" do
    player = Player.new("Bob")
    card1 = Card.new("10", "Hearts")
    card2 = Card.new("5", "Spades")

    player.receive_card(card1)
    player.receive_card(card2)

    assert_equal 2, player.hand.size
    assert_includes player.hand, card1
    assert_includes player.hand, card2
  end

  test "player calculates hand value correctly" do
    player = Player.new("Charlie")
    player.receive_card(Card.new("10", "Hearts"))
    player.receive_card(Card.new("7", "Diamonds"))

    assert_equal 17, player.hand_value

    player.receive_card(Card.new("4", "Clubs"))
    assert_equal 21, player.hand_value
  end
  test "player detects bust correctly" do
    player = Player.new("Dana")
    player.receive_card(Card.new("10", "Hearts"))
    player.receive_card(Card.new("8", "Diamonds"))
    player.receive_card(Card.new("5", "Clubs"))

    assert player.busted?
  end

  test "player detects ace in hand and unset ace value" do
    player = Player.new("Eve")
    ace_card = Card.new("Ace", "Hearts")
    player.receive_card(ace_card)
    player.receive_card(Card.new("5", "Diamonds"))

    assert player.ace_in_hand?
    assert player.ace_value_unset?
  end

  test "player detects blackjack correctly" do
    player = Player.new("Frank")
    player.receive_card(Card.new("Ace", "Hearts"))
    player.manually_set_ace_value("Ace of Hearts", 11)
    player.receive_card(Card.new("King", "Diamonds"))

    assert player.blackjack?
  end

  test "player does not detect blackjack with more than two cards" do
    player = Player.new("Grace")
    player.receive_card(Card.new("Ace", "Hearts"))
    player.manually_set_ace_value("Ace of Hearts", 11)
    player.receive_card(Card.new("King", "Diamonds"))
    player.receive_card(Card.new("2", "Clubs"))

    refute player.blackjack?
  end

  test "player can clear hand" do
    player = Player.new("Hank")
    player.receive_card(Card.new("10", "Hearts"))
    player.receive_card(Card.new("7", "Diamonds"))

    assert_equal 2, player.hand.size

    player.clear_hand
    assert_empty player.hand
  end

  test "hand value with ace set to 11" do
    player = Player.new("Jack")
    ace_card = Card.new("Ace", "Hearts")
    ace_card.manually_set_ace_value(11)
    player.receive_card(ace_card)
    player.receive_card(Card.new("7", "Diamonds"))

    assert_equal 18, player.hand_value
  end

  test "hand value with ace set to 1" do
    player = Player.new("Kate")
    ace_card = Card.new("Ace", "Hearts")
    ace_card.manually_set_ace_value(1)
    player.receive_card(ace_card)
    player.receive_card(Card.new("7", "Diamonds"))

    assert_equal 8, player.hand_value
  end

  test "multiple aces in hand" do
    player = Player.new("Leo")
    ace_card1 = Card.new("Ace", "Hearts")
    ace_card1.manually_set_ace_value(11)
    ace_card2 = Card.new("Ace", "Diamonds")
    ace_card2.manually_set_ace_value(1)
    player.receive_card(ace_card1)
    player.receive_card(ace_card2)
    player.receive_card(Card.new("9", "Clubs"))

    assert_equal 21, player.hand_value
  end

  test "no ace in hand" do
    player = Player.new("Mia")
    player.receive_card(Card.new("10", "Hearts"))
    player.receive_card(Card.new("7", "Diamonds"))

    refute player.ace_in_hand?
    refute player.ace_value_unset?
  end

  test "ace in hand but ace value set" do
    player = Player.new("Nina")
    ace_card = Card.new("Ace", "Hearts")
    ace_card.manually_set_ace_value(11)
    player.receive_card(ace_card)
    player.receive_card(Card.new("5", "Diamonds"))

    assert player.ace_in_hand?
    refute player.ace_value_unset?
  end

  test "hand value with no cards" do
    player = Player.new("Owen")
    assert_equal 0, player.hand_value
  end

  test "busted? with hand value exactly 21" do
    player = Player.new("Paul")
    player.receive_card(Card.new("10", "Hearts"))
    player.receive_card(Card.new("A", "Diamonds"))
    player.receive_card(Card.new("K", "Clubs"))

    refute player.busted?
  end

  test "busted? with hand value just over 21" do
    player = Player.new("Quinn")
    player.receive_card(Card.new("10", "Hearts"))
    player.receive_card(Card.new("9", "Diamonds"))
    player.receive_card(Card.new("3", "Clubs"))

    assert player.busted?
  end

  test "blackjack? with hand value less than 21" do
    player = Player.new("Rita")
    player.receive_card(Card.new("A", "Hearts"))
    player.receive_card(Card.new("9", "Diamonds"))

    refute player.blackjack?
  end

  test "blackjack? with more than two cards but hand value 21" do
    player = Player.new("Sam")
    player.receive_card(Card.new("7", "Hearts"))
    player.receive_card(Card.new("7", "Diamonds"))
    player.receive_card(Card.new("7", "Clubs"))

    refute player.blackjack?
  end

  test "receiving multiple cards updates hand correctly" do
    player = Player.new("Tina")
    cards = [
      Card.new("2", "Hearts"),
      Card.new("3", "Diamonds"),
      Card.new("4", "Clubs")
    ]

    cards.each { |card| player.receive_card(card) }

    assert_equal 3, player.hand.size
    cards.each { |card| assert_includes player.hand, card }
  end

  test "clearing hand on empty hand does not raise error" do
    player = Player.new("Uma")
    assert_nothing_raised do
      player.clear_hand
    end
  end

  test "show_hand on empty hand returns empty array" do
    player = Player.new("Vik")
    assert_equal [], player.show_hand
  end

  test "receiving nil card does not change hand" do
    player = Player.new("Walt")
    initial_hand_size = player.hand.size
    player.receive_card(nil)
    assert_equal initial_hand_size, player.hand.size
    assert player.hand.empty?
  end

  test "hand value with nil card" do
    player = Player.new("Xena")
    player.receive_card(nil)
    player.receive_card(Card.new("5", "Diamonds"))

    assert_equal 5, player.hand_value
  end

  test "busted? with nil card in hand" do
    player = Player.new("Yara")
    player.receive_card(nil)
    player.receive_card(Card.new("10", "Hearts"))
    player.receive_card(Card.new("12", "Diamonds"))

    assert player.busted?
  end

  test "ace_in_hand? with nil card in hand" do
    player = Player.new("Zack")
    player.receive_card(nil)
    player.receive_card(Card.new("Ace", "Hearts"))

    assert player.ace_in_hand?
  end

  test "ace_value_unset? with nil card in hand" do
    player = Player.new("Amy")
    ace_card = Card.new("Ace", "Hearts")
    player.receive_card(nil)
    player.receive_card(ace_card)

    assert player.ace_value_unset?
  end

  test "blackjack? with nil card in hand" do
    player = Player.new("Ben")
    player.receive_card(nil)
    player.receive_card(Card.new("Ace", "Hearts"))
    player.receive_card(Card.new("King", "Diamonds"))

    assert player.blackjack?
  end

  test "receiving duplicate cards" do
    player = Player.new("Cathy")
    card = Card.new("7", "Hearts")
    player.receive_card(card)
    player.receive_card(card)

    assert_equal 1, player.hand.size
    assert_equal [ card ], player.hand
  end
end
