require_relative "../test_helper"

class DealerTest < ActiveSupport::TestCase
  def setup
    @dealer = Dealer.new
  end

  test "dealer initializes with correct name" do
    assert_equal "Dealer", @dealer.name
  end

  test "dealer can receive and show cards" do
    card1 = Card.new("Ace", "Hearts")
    card2 = Card.new("10", "Spades")
    @dealer.receive_card(card1)
    @dealer.receive_card(card2)
    assert_equal [ "Ace of Hearts", "10 of Spades" ], @dealer.show_hand
  end

  test "dealer calculates hand value correctly" do
    card1 = Card.new("Ace", "Hearts")
    card2 = Card.new("10", "Spades")
    @dealer.receive_card(card1)
    @dealer.receive_card(card2)
    @dealer.adjust_ace_values_for_dealer
    assert_equal 21, @dealer.hand_value
  end

  test "dealer clears hand correctly" do
    card = Card.new("5", "Hearts")
    @dealer.receive_card(card)
    @dealer.clear_hand
    assert_empty @dealer.show_hand
  end

  test "dealer detects blackjack correctly" do
    card1 = Card.new("Ace", "Hearts")
    card2 = Card.new("King", "Spades")
    @dealer.receive_card(card1)
    @dealer.receive_card(card2)
    @dealer.adjust_ace_values_for_dealer
    assert @dealer.blackjack?
  end

  test "dealer does not detect blackjack with more than two cards" do
    card1 = Card.new("Ace", "Hearts")
    card2 = Card.new("5", "Spades")
    card3 = Card.new("5", "Diamonds")
    @dealer.receive_card(card1)
    @dealer.receive_card(card2)
    @dealer.receive_card(card3)
    refute @dealer.blackjack?
  end

  test "dealer detects bust correctly" do
    card1 = Card.new("King", "Hearts")
    card2 = Card.new("Queen", "Spades")
    card3 = Card.new("5", "Diamonds")
    @dealer.receive_card(card1)
    @dealer.receive_card(card2)
    @dealer.receive_card(card3)
    assert @dealer.busted?
  end

  test "dealer ace in hand and unset ace value detection" do
    ace_card = Card.new("Ace", "Hearts")
    @dealer.receive_card(ace_card)
    @dealer.receive_card(Card.new("5", "Diamonds"))

    assert @dealer.ace_in_hand?
    assert @dealer.ace_value_unset?
  end

  test "dealer ace in hand and set ace value detection" do
    ace_card = Card.new("Ace", "Hearts")
    ace_card.manually_set_ace_value(11)
    @dealer.receive_card(ace_card)
    @dealer.receive_card(Card.new("5", "Diamonds"))

    assert @dealer.ace_in_hand?
    refute @dealer.ace_value_unset?
  end

  test "dealer hand value with multiple aces" do
    ace_card1 = Card.new("Ace", "Hearts")
    ace_card2 = Card.new("Ace", "Spades")
    ace_card1.manually_set_ace_value(11)
    ace_card2.manually_set_ace_value(1)
    @dealer.receive_card(ace_card1)
    @dealer.receive_card(ace_card2)
    assert_equal 12, @dealer.hand_value
  end

  test "dealer adjusts ace values correctly" do
    ace_card1 = Card.new("Ace", "Hearts")
    ace_card2 = Card.new("Ace", "Spades")

    @dealer.receive_card(ace_card1)
    @dealer.receive_card(ace_card2)

    @dealer.adjust_ace_values_for_dealer

    assert_includes [ 1, 11 ], ace_card1.set_ace_value
    assert_includes [ 1, 11 ], ace_card2.set_ace_value

    assert_equal 12, @dealer.hand_value
  end

  test "dealer adjusts ace value to prevent bust" do
    ace_card = Card.new("Ace", "Hearts")
    @dealer.receive_card(ace_card)
    @dealer.receive_card(Card.new("King", "Spades"))
    @dealer.receive_card(Card.new("5", "Diamonds"))

    @dealer.adjust_ace_values_for_dealer

    assert_equal 1, ace_card.set_ace_value
    assert_equal 16, @dealer.hand_value
  end

  test "dealer adjusts ace value to maximize hand value without busting" do
    ace_card = Card.new("Ace", "Hearts")
    @dealer.receive_card(ace_card)
    @dealer.receive_card(Card.new("7", "Spades"))

    @dealer.adjust_ace_values_for_dealer

    assert_equal 11, ace_card.set_ace_value
    assert_equal 18, @dealer.hand_value
  end

  test "dealer does not adjust ace values when no ace in hand" do
    @dealer.receive_card(Card.new("10", "Hearts"))
    @dealer.receive_card(Card.new("7", "Spades"))

    @dealer.adjust_ace_values_for_dealer

    assert_equal 17, @dealer.hand_value
  end

  test "dealer does not adjust ace values when ace value already set" do
    ace_card = Card.new("Ace", "Hearts")
    ace_card.manually_set_ace_value(11)
    @dealer.receive_card(ace_card)
    @dealer.receive_card(Card.new("7", "Spades"))

    @dealer.adjust_ace_values_for_dealer

    assert_equal 18, @dealer.hand_value
  end

  test "dealer adjusts ace value correctly with multiple aces" do
    ace_card1 = Card.new("Ace", "Hearts")
    ace_card2 = Card.new("Ace", "Spades")
    @dealer.receive_card(ace_card1)
    @dealer.receive_card(ace_card2)
    @dealer.receive_card(Card.new("9", "Diamonds"))

    @dealer.adjust_ace_values_for_dealer

    assert_equal 11, ace_card1.set_ace_value
    assert_equal 1, ace_card2.set_ace_value
    assert_equal 21, @dealer.hand_value
  end

  test "dealer adjusts ace value to 1 to avoid bust with multiple aces" do
    ace_card1 = Card.new("Ace", "Hearts")
    ace_card2 = Card.new("Ace", "Spades")
    @dealer.receive_card(ace_card1)
    @dealer.receive_card(ace_card2)
    @dealer.receive_card(Card.new("King", "Diamonds"))
    @dealer.receive_card(Card.new("5", "Clubs"))

    @dealer.adjust_ace_values_for_dealer

    assert_equal 1, ace_card1.set_ace_value
    assert_equal 1, ace_card2.set_ace_value
    assert_equal 17, @dealer.hand_value
  end

  test "dealer adjusts ace value correctly when only one ace needs adjustment" do
    ace_card1 = Card.new("Ace", "Hearts")
    ace_card2 = Card.new("Ace", "Spades")
    ace_card1.manually_set_ace_value(11)
    @dealer.receive_card(ace_card1)
    @dealer.receive_card(ace_card2)
    @dealer.receive_card(Card.new("5", "Diamonds"))

    @dealer.adjust_ace_values_for_dealer

    assert_equal 11, ace_card1.set_ace_value
    assert_equal 1, ace_card2.set_ace_value
    assert_equal 17, @dealer.hand_value
  end

  test "dealer adjusts ace value correctly when only one ace needs adjustment to avoid bust" do
    ace_card1 = Card.new("Ace", "Hearts")
    ace_card2 = Card.new("Ace", "Spades")
    @dealer.receive_card(ace_card1)
    @dealer.receive_card(ace_card2)
    @dealer.receive_card(Card.new("King", "Diamonds"))
    @dealer.receive_card(Card.new("5", "Clubs"))

    @dealer.adjust_ace_values_for_dealer

    assert_equal 1, ace_card1.set_ace_value
    assert_equal 1, ace_card2.set_ace_value
    assert_equal 17, @dealer.hand_value
  end
end
