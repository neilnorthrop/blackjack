class Player
  attr_reader :name

  def initialize(name)
    @name = name
    @hand = []
  end

  def receive_card(card)
    @hand << card
  end

  def show_hand
    @hand.dup
  end

  def clear_hand
    @hand.clear
  end
end