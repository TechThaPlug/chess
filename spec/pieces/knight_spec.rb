# frozen_string_literal: true

require 'spec_helper'
require_relative '../../lib/pieces/knight'

RSpec.describe Knight do
  subject(:knight) { described_class.new(:white, [4, 4]) }

  describe '#symbol' do
    it 'returns the white knight symbol' do
      expect(knight.symbol).to eq('♘')
    end
  end

  describe '#valid_moves' do
    let(:board) { Array.new(8) { Array.new(8) } }

    it 'returns all eight possible moves from the center' do
      expect(knight.valid_moves(board)).to contain_exactly([2, 3], [2, 5], [3, 2], [3, 6], [5, 2], [5, 6], [6, 3],
                                                           [6, 5])
    end

    it 'allows jumping over other pieces' do
      board[3][4] = Piece.new(:white, [3, 4])

      expect(knight.valid_moves(board)).to include([2, 3])
    end

    it 'does not capture friendly pieces' do
      board[2][3] = Piece.new(:white, [2, 3])

      expect(knight.valid_moves(board)).not_to include([2, 3])
    end

    it 'can capture enemy pieces' do
      board[2][3] = Piece.new(:black, [2, 3])

      expect(knight.valid_moves(board)).to include([2, 3])
    end

    it 'does not move outside the board' do
      edge_knight = described_class.new(:white, [0, 0])

      expect(edge_knight.valid_moves(board)).to contain_exactly([1, 2], [2, 1])
    end
  end
end
