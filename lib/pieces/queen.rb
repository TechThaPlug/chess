# frozen_string_literal: true

require_relative '../piece'

# Represents a queen and its diagonal and straight-line movement.
class Queen < Piece
  DIRECTIONS = [
    [-1, -1], [-1, 0], [-1, 1],
    [0, -1],           [0, 1],
    [1, -1], [1, 0], [1, 1]
  ].freeze

  def symbol
    color == :white ? '♕' : '♛'
  end

  def valid_moves(board)
    moves = []

    DIRECTIONS.each do |row_offset, column_offset|
      row = position[0] + row_offset
      column = position[1] + column_offset

      while inside_board?(row, column)
        target = board[row][column]

        break if friendly?(target)

        moves << [row, column]
        break if enemy?(target)

        row += row_offset
        column += column_offset
      end
    end

    moves
  end
end
