# Dummy class to allow Marshal reading of Essentials moves.
module GameData
  class Move
  end
end

class Supply
  private

  # Read Essentials moves.
  # @note The moves' only change of fields name is 'base_damage' -> 'power' in v21
  def read_moves
    $phase_tracker.update_subphase(:subphase_supply_essentials_moves)
    records = File.open(File.join($data.source_path, 'Data/moves.dat'), 'rb') { |file| Marshal.load(file) }

    moves = []
    records.each_value do |move|
      moves << {
        id: move.instance_variable_get(:@id),
        real_name: move.instance_variable_get(:@real_name),
        real_description: move.instance_variable_get(:@real_description),
        type: move.instance_variable_get(:@type),
        category: move.instance_variable_get(:@category),
        power: move.instance_variable_get(:@power) || move.instance_variable_get(:@base_damage),
        accuracy: move.instance_variable_get(:@accuracy),
        total_pp: move.instance_variable_get(:@total_pp),
        effect_chance: move.instance_variable_get(:@effect_chance),
        target: move.instance_variable_get(:@target),
        priority: move.instance_variable_get(:@priority),
        flags: move.instance_variable_get(:@flags),
        function_code: move.instance_variable_get(:@function_code)
      }
    end

    @warehouse.essentials_moves = moves.uniq { |move| move.fetch(:id) }
    $phase_tracker.update_progress(30)
  end
end
