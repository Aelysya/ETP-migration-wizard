# Dummy class to allow Marshal reading of Essentials types.
module GameData
  class Type
  end
end

class Supply
  private

  # Read Essentials types.
  # @note Types' useful fields do not change from Essentials v19 to v22.
  def read_types
    $phase_tracker.update_subphase(:subphase_supply_essentials_types)
    records = File.open(File.join($data.source_path, 'Data/types.dat'), 'rb') { |file| Marshal.load(file) }

    types = []
    records.each_value do |type|
      types << {
        id: type.instance_variable_get(:@id),
        real_name: type.instance_variable_get(:@real_name),
        weaknesses: type.instance_variable_get(:@weaknesses),
        resistances: type.instance_variable_get(:@resistances),
        immunities: type.instance_variable_get(:@immunities)
      }
    end

    @warehouse.essentials_types = types.uniq { |type| type.fetch(:id) }
    $phase_tracker.update_progress(20)
  end
end
