require_relative "../test_helper"

class CardTest < ActiveSupport::TestCase
  test "card value for numbered cards" do
    card = Card.new("7", "Hearts")
    assert_equal 7, card.card_value
  end

  test "card value for face cards" do
    card = Card.new("King", "Spades")
    assert_equal 10, card.card_value
  end

  test "card value for Ace without set value" do
    ace_card = Card.new("Ace", "Hearts")
    assert_equal 11, ace_card.card_value
  end

  test "card value for Ace with set value" do
    card = Card.new("Ace", "Diamonds")
    card.manually_set_ace_value(11)
    assert_equal 11, card.card_value
  end

  test "card string representation" do
    card = Card.new("3", "Clubs")
    assert_equal "3 of Clubs", card.to_s
  end

  test "card identifies Ace correctly" do
    ace_card = Card.new("Ace", "Hearts")
    non_ace_card = Card.new("10", "Spades")
    assert ace_card.ace?
    refute non_ace_card.ace?
  end

  test "card ace value unset check" do
    ace_card = Card.new("Ace", "Hearts")
    assert ace_card.ace_value_unset?

    ace_card.manually_set_ace_value(1)
    refute ace_card.ace_value_unset?
  end

  test "card set ace value method" do
    ace_card = Card.new("Ace", "Hearts")
    assert_nil ace_card.manually_set_ace_value(5)

    assert_equal 1, ace_card.manually_set_ace_value(1)
    assert_equal 11, ace_card.manually_set_ace_value(11)
  end

  test "card set ace value with invalid input" do
    ace_card = Card.new("Ace", "Hearts")
    assert_nil ace_card.manually_set_ace_value(3)
    assert_nil ace_card.manually_set_ace_value("high")
  end

  test "card to_s method for face cards" do
    jack_card = Card.new("Jack", "Diamonds")
    queen_card = Card.new("Queen", "Clubs")
    king_card = Card.new("King", "Spades")

    assert_equal "Jack of Diamonds", jack_card.to_s
    assert_equal "Queen of Clubs", queen_card.to_s
    assert_equal "King of Spades", king_card.to_s
  end

  test "card to_s method for Ace" do
    ace_card = Card.new("Ace", "Hearts")
    assert_equal "Ace of Hearts", ace_card.to_s
  end

  test "card value for multiple Aces" do
    ace_card1 = Card.new("Ace", "Hearts")
    ace_card2 = Card.new("Ace", "Spades")

    ace_card1.manually_set_ace_value(11)
    ace_card2.manually_set_ace_value(1)

    assert_equal 11, ace_card1.card_value
    assert_equal 1, ace_card2.card_value
  end
end
