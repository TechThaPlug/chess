# frozen_string_literal: true

require 'spec_helper'
require_relative '../../lib/pieces/king'

RSpec.describe King do
  subject(:king) { described_class.new(:white, [4, 4]) }

  let(:board) { Array.new(8) { Array.new(8) } }

  describe '#symbol' do
    it 'returns the white king symbol' do
      expect(king.symbol).to eq('♔')
    end
  end

  describe '#valid_moves' do
    it 'returns all eight possible moves from the center' do
      expect(king.valid_moves(board)).to contain_exactly([3, 3], [3, 4], [3, 5], [4, 3], [4, 5], [5, 3], [5, 4], [5, 5])
    end

    it 'does not move outside the board' do
      edge_king = described_class.new(:white, [0, 0])

      expect(edge_king.valid_moves(board)).to contain_exactly([0, 1], [1, 0], [1, 1])
    end

    it 'cannot capture friendly pieces' do
      board[3][3] = Piece.new(:white, [3, 3])

      expect(king.valid_moves(board)).not_to include([3, 3])
    end

    it 'can capture enemy pieces' do
      board[3][3] = Piece.new(:black, [3, 3])

      expect(king.valid_moves(board)).to include([3, 3])
    end
  end
end
