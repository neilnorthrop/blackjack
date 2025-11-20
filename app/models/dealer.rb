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
    aces = @hand.select(&:ace?)
    return if aces.empty?

    fixed_aces, unset_aces = aces.partition { |ace| ace.set_ace_value.present? }
    total = non_ace_total + fixed_aces.sum(&:card_value)

    unset_aces.each do |ace|
      ace.manually_set_ace_value(11)
      total += 11
    end

    unset_aces.reverse_each do |ace|
      break if total <= 21

      ace.manually_set_ace_value(1)
      total -= 10
    end
  end

  def non_ace_total
    @hand.reject(&:ace?).map(&:card_value).sum
  end
end
