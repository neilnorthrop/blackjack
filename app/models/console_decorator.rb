require_relative "application"

class ConsoleDecorator
  def self.clear_screen
    system("clear") || system("cls")
  end

  def self.pause
    puts "\nPress Enter to continue..."
    STDIN.gets
  end

  def self.print_line(line)
    STDOUT.puts line
  end

  def self.print_line_spacer
    STDOUT.puts "-" * 40
    STDOUT.puts ""
  end

  def self.print_and_get_input(prompt)
    print_line(prompt)
    STDIN.gets.chomp
  end

  def self.print(line)
    STDOUT.print line
  end
end
