require_relative "application"

class Deck
  attr_reader :initial_cards, :drawn_cards

  def initialize(initial_cards = [])
    @initial_cards = initial_cards.empty? ? default_deck : initial_cards.dup.shuffle
    @drawn_cards = []
  end

  def default_deck
    Card::SUITS.flat_map do |suit|
      Card::RANKS.map { |rank| Card.new(rank, suit) }
    end.shuffle
  end

  def draw_card
    return nil if @initial_cards.empty?

    card = @initial_cards.shift
    @drawn_cards << card
    card
  end

  def reshuffle
    @initial_cards += @drawn_cards
    @drawn_cards.clear
    @initial_cards.shuffle!
  end
end
