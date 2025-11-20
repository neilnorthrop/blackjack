require_relative "../test_helper"

class DeckTest < ActiveSupport::TestCase
  test "deck initializes with 52 cards" do
    deck = Deck.new
    assert_equal 52, deck.initial_cards.size
  end

  test "deck shuffles cards" do
    deck1 = Deck.new
    deck2 = Deck.new
    deck2.reshuffle
    refute_equal deck1.initial_cards, deck2.initial_cards
  end

  test "deck deals a card" do
    deck = Deck.new
    initial_size = deck.initial_cards.size
    card = deck.draw_card
    assert card.is_a?(Card)
    assert_equal initial_size - 1, deck.initial_cards.size
  end

  test "deck reshuffles after all cards are dealt" do
    deck = Deck.new
    52.times { deck.draw_card }
    assert_nil deck.draw_card
    deck.reshuffle
    assert_not_nil deck.draw_card
  end
  test "deck can be initialized with custom cards" do
    custom_cards = [ Card.new("1", "Love"), Card.new("13", "Antacid") ]
    deck = Deck.new(custom_cards)
    assert_equal 2, deck.initial_cards.size
    deck.initial_cards.each do |card|
      assert custom_cards.include?(card)
    end
  end

  test "deck deals nil when empty" do
    deck = Deck.new([ Card.new("1", "Spade") ])
    deck.draw_card
    assert_nil deck.draw_card
  end

  test "deck reshuffles drawn cards back into the deck" do
    deck = Deck.new
    drawn_cards = []
    5.times { drawn_cards << deck.draw_card }
    assert_equal 5, deck.drawn_cards.size
    deck.reshuffle
    assert_equal 52, deck.initial_cards.size
  end
end
