# frozen_string_literal: true

require_relative 'game'

puts 'Welcome to Ruby Chess!'
puts '1. New game'
puts '2. Load saved game'

choice = gets&.strip

game = if choice == '2'
         begin
           Game.load
         rescue Errno::ENOENT, ArgumentError
           puts 'Could not load saved game. Starting a new game.'
           Game.new
         end
       else
         Game.new
       end

game.play
