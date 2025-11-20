require_relative "application"

class Dealer < Player
  NAME = "Dealer"

  def initialize
    super(NAME)
  end

  def adjust_ace_values_for_dealer
    set_dealer_ace_value if ace_in_hand?
  end

  private

  def set_dealer_ace_value
    @hand.map do |card|
      next unless card.ace? && card.set_ace_value.nil?
      hand_value + 11 <= 21 ? card.manually_set_ace_value(11) : card.manually_set_ace_value(1)
    end
  end
end
