class Deck

  def initialize(initial_cards = [])
    @initial_cards = initial_cards.empty? ? default_deck : initial_cards.dup.shuffle
    @drawn_cards = []
  end

  def default_deck
    (Array.new(13) {|i| "#{i}-Spade" } +
    Array.new(13) {|i| "#{i}-Heart" } +
    Array.new(13) {|i| "#{i}-Diamond" } +
    Array.new(13) {|i| "#{i}-Club" }).shuffle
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