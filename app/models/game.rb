class Game < ApplicationRecord
  STATES = %w[player_turn dealer_turn finished].freeze

  validates :state, inclusion: { in: STATES }
  validate :players_present

  def finished?
    state == "finished"
  end

  def in_progress?
    state != "finished"
  end

  def current_player
    return if finished? || active_player_index.nil?

    Array(players)[active_player_index]
  end

  def player_turn?
    state == "player_turn"
  end

  def dealer_turn?
    state == "dealer_turn"
  end

  def players_present
    errors.add(:players, "must include at least one player") if players.blank?
  end

  def dealer_cards
    dealer_hand || []
  end

  def visible_dealer_cards
    return dealer_cards unless player_turn?

    dealer_cards.map.with_index do |card, index|
      next card if index.positive?

      card.merge("hidden" => true)
    end
  end
end
