require_relative "application"

class Player
  attr_reader :name, :hand

  def initialize(name)
    @name = name
    @hand = []
  end

  def receive_card(card)
    return if card.nil?
    return if @hand.any? { |c| c.to_s == card.to_s } # Prevent duplicate cards
    @hand << card
  end

  def show_hand
    @hand.collect(&:to_s)
  end

  def clear_hand
    @hand.clear
  end

  def hand_value
    compute_hand_value(@hand)
  end

  def busted?
    hand_value > 21
  end

  def ace_in_hand?
    @hand.any?(&:ace?)
  end

  def ace_value_unset?
    @hand.any? { |card| card.ace_value_unset? }
  end

  def blackjack?
    hand_value == 21 && @hand.size == 2
  end

  def manually_set_ace_value(ace_search_string, value)
    card = @hand.find { |c| c if c.ace? && c.to_s == ace_search_string }
    card.manually_set_ace_value(value) if card
  end

  private

  def compute_hand_value(cards)
    values = Array(cards).map { |card| card.card_value }
    total = values.sum
    ace_count = Array(cards).count { |card| card.present? && card.ace? }

    while total > 21 && ace_count.positive?
      total -= 10
      ace_count -= 1
    end

    total
  end
end
