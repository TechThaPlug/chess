# frozen_string_literal: true

require 'spec_helper'
require_relative '../../lib/pieces/rook'

RSpec.describe Rook do
  subject(:rook) { described_class.new(:white, [4, 4]) }

  let(:board) { Array.new(8) { Array.new(8) } }

  describe '#symbol' do
    it 'returns the white rook symbol' do
      expect(rook.symbol).to eq('♖')
    end
  end

  describe '#valid_moves' do
    it 'returns fourteen moves from the center' do
      expect(rook.valid_moves(board)).to contain_exactly([3, 4], [2, 4], [1, 4], [0, 4], [5, 4], [6, 4], [7, 4],
                                                         [4, 3], [4, 2], [4, 1], [4, 0], [4, 5], [4, 6], [4, 7])
    end

    it 'cannot move through friendly pieces' do
      board[3][4] = Piece.new(:white, [3, 4])

      expect(rook.valid_moves(board)).not_to include([2, 4])
    end

    it 'can capture enemy pieces but cannot move beyond them' do
      board[3][4] = Piece.new(:black, [3, 4])

      moves = rook.valid_moves(board)

      expect(moves).to include([3, 4])
      expect(moves).not_to include([2, 4])
    end

    it 'does not move diagonally' do
      expect(rook.valid_moves(board)).not_to include(
        [3, 3], [3, 5], [5, 3], [5, 5]
      )
    end
  end
end
