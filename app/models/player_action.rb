require_relative "application"

class PlayerAction
  attr_reader :action

  def initialize(action)
    @action = action
  end

  def hit?
    @action == "hit"
  end

  def stand?
    @action == "stand"
  end
end
