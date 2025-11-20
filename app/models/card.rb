require_relative "application"

class Card
  SUITS = %w[Heart Diamond Club Spade].freeze
  RANKS = {
    "Ace": "1",
    "2": "2",
    "3": "3",
    "4": "4",
    "5": "5",
    "6": "6",
    "7": "7",
    "8": "8",
    "9": "9",
    "10": "10",
    "Jack": "11",
    "Queen": "12",
    "King": "13"
}.freeze

  attr_reader :suit, :rank
  attr_accessor :set_ace_value

  def initialize(rank, suit, set_ace_value = nil)
    @rank = rank
    @suit = suit
    @set_ace_value = set_ace_value
  end

  def card_value
    case rank
    when "Ace" then set_ace_value.to_i
    when "King", "Queen", "Jack" then 10
    else rank.to_i
    end
  end

  def to_s
    "#{rank} of #{suit}"
  end

  def manually_set_ace_value(value)
    return nil unless value.is_a?(Integer) && (value == 1 || value == 11)
    @set_ace_value = value
  end

  def ace?
    rank == "Ace"
  end

  def ace_value_unset?
    ace? && set_ace_value.nil?
  end
end
