# frozen_string_literal: true

require 'spec_helper'
require 'tmpdir'
require_relative '../lib/game'

RSpec.describe Game do
  subject(:game) { described_class.new }

  describe '#initialize' do
    it 'starts with White to move' do
      expect(game.current_player).to eq(:white)
    end

    it 'rejects an invalid player' do
      expect { described_class.new(current_player: :green) }
        .to raise_error(ArgumentError, 'Invalid player')
    end
  end

  describe '#play_move' do
    it 'accepts a legal move by the current player' do
      expect(game.play_move([6, 4], [4, 4])).to be true
    end

    it 'switches players after a successful move' do
      game.play_move([6, 4], [4, 4])

      expect(game.current_player).to eq(:black)
    end

    it 'rejects a move by the wrong player' do
      expect(game.play_move([1, 4], [3, 4])).to be false
      expect(game.current_player).to eq(:white)
    end

    it 'does not switch players after an illegal move' do
      expect(game.play_move([6, 4], [3, 4])).to be false
      expect(game.current_player).to eq(:white)
    end
  end

  describe '#save and .load' do
    it 'saves and restores the current game' do
      Dir.mktmpdir do |directory|
        path = File.join(directory, 'chess_save.json')

        game.play_move([6, 4], [4, 4])
        game.save(path)

        loaded_game = described_class.load(path)

        expect(loaded_game.current_player).to eq(:black)
        expect(loaded_game.board.piece_at([4, 4])).to be_a(Pawn)
        expect(loaded_game.board.piece_at([6, 4])).to be_nil
      end
    end

    it 'rejects an invalid save file' do
      Dir.mktmpdir do |directory|
        path = File.join(directory, 'invalid.json')
        File.write(path, 'invalid JSON')

        expect { described_class.load(path) }
          .to raise_error(ArgumentError, 'Invalid save file')
      end
    end
  end
end
