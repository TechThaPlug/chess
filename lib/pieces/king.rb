# frozen_string_literal: true

require_relative '../piece'

# Represents a king and its movement rules.
class King < Piece
  DIRECTIONS = [
    [-1, -1], [-1, 0], [-1, 1],
    [0, -1],           [0, 1],
    [1, -1], [1, 0], [1, 1]
  ].freeze

  def symbol
    color == :white ? '♔' : '♚'
  end

  def valid_moves(board)
    DIRECTIONS.filter_map do |row_offset, column_offset|
      row = position[0] + row_offset
      column = position[1] + column_offset

      next unless inside_board?(row, column)

      target = board[row][column]
      next if friendly?(target)

      [row, column]
    end
  end
end
