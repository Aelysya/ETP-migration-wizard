# Dummy class to allow Marshal reading of Essentials abilities.
module GameData
  class Ability
  end
end

class Supply
  private

  # Read Essentials abilities.
  # @note Abilities' useful fields do not change from Essentials v19 to v22.
  def read_abilities
    $phase_tracker.update_subphase(:subphase_supply_essentials_abilities)
    records = File.open(File.join($data.source_path, 'Data/abilities.dat'), 'rb') { |file| Marshal.load(file) }

    abilities = []
    records.each_value do |ability|
      abilities << {
        id: ability.instance_variable_get(:@id),
        real_name: ability.instance_variable_get(:@real_name),
        real_description: ability.instance_variable_get(:@real_description)
      }
    end

    @warehouse.essentials_abilities = abilities.uniq { |ability| ability.fetch(:id) }
    $phase_tracker.update_progress(10)
  end
end
