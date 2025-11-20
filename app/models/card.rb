require_relative "application"

class Card
  SUITS = %w[Hearts Diamonds Clubs Spades].freeze
  RANKS = %w[Ace 2 3 4 5 6 7 8 9 10 Jack Queen King].freeze

  attr_reader :suit, :rank
  attr_accessor :set_ace_value, :hidden

  def initialize(rank, suit, set_ace_value = nil, hidden: false)
    @rank = rank
    @suit = suit
    @set_ace_value = set_ace_value
    @hidden = hidden
  end

  def card_value
    case card["rank"]
    when "Ace" then set_ace_value || 11 # Default to 11 if not set
    when "King", "Queen", "Jack" then 10
    else card["rank"].to_i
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

  def ace_value
    set_ace_value
  end

  def hidden?
    !!hidden
  end

  def hide!
    self.hidden = true
  end

  def reveal!
    self.hidden = false
  end

  def to_h
    { "rank" => rank, "suit" => suit, "hidden" => hidden? }
  end

  def self.from_hash(data)
    new(data["rank"], data["suit"], data["set_ace_value"], hidden: data["hidden"])
  end
end
