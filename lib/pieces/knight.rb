# frozen_string_literal: true

require_relative '../piece'

# Represents a knight and its L-shape movement.
class Knight < Piece
  OFFSETS = [
    [-2, -1], [-2, 1],
    [-1, -2], [-1, 2],
    [1, -2], [1, 2],
    [2, -1], [2, 1]
  ].freeze

  def symbol
    color == :white ? '♘' : '♞'
  end

  def valid_moves(board)
    OFFSETS.filter_map do |row_offset, column_offset|
      row = position[0] + row_offset
      column = position[1] + column_offset

      next unless inside_board?(row, column)

      target = board[row][column]
      next if friendly?(target)

      [row, column]
    end
  end
end
