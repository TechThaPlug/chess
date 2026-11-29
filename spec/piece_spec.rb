# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Piece do
  subject(:piece) { described_class.new(:white, [6, 4]) }

  describe '#initialize' do
    it 'stores the piece color' do
      expect(piece.color).to eq(:white)
    end

    it 'stores the piece position' do
      expect(piece.position).to eq([6, 4])
    end

    it 'starts with has_moved set to false' do
      expect(piece.has_moved).to be(false)
    end

    it 'rejects an invalid color' do
      expect { described_class.new(:red, [6, 4]) }
        .to raise_error(ArgumentError, 'Invalid piece color')
    end

    it 'rejects an invalid position' do
      expect { described_class.new(:white, [8, 4]) }
        .to raise_error(ArgumentError, 'Invalid board position')
    end
  end

  describe '#friendly?' do
    it 'recognizes a piece of the same color' do
      other_piece = described_class.new(:white, [5, 4])

      expect(piece.friendly?(other_piece)).to be(true)
    end
  end

  describe '#enemy?' do
    it 'recognizes an opposing piece' do
      enemy = described_class.new(:black, [1, 4])

      expect(piece.enemy?(enemy)).to be(true)
    end
  end

  describe '#inside_board?' do
    it 'accepts valid coordinates' do
      expect(piece.inside_board?(7, 7)).to be(true)
    end

    it 'rejects coordinates outside the board' do
      expect(piece.inside_board?(8, 4)).to be(false)
    end
  end

  describe '#move_to' do
    it 'updates the piece position' do
      piece.move_to([5, 4])

      expect(piece.position).to eq([5, 4])
    end

    it 'marks the piece as moved' do
      piece.move_to([5, 4])

      expect(piece.has_moved).to be(true)
    end
  end
end
