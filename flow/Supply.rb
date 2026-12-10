# Class responsible for reading entities and store them in the Warehouse.
class Supply
  # The warehouse instance for storing entities.
  # @return [Warehouse]
  attr_accessor :warehouse

  # Initializes the Supply instance.
  # @param warehouse [Warehouse] the Warehouse to store read entities.
  def initialize(warehouse)
    @warehouse = warehouse
  end

  # Read Essentials entities and store them in the Warehouse
  def supply_essentials
    read_abilities
    $phase_tracker.update_progress(10)
    $phase_tracker.update_subprogress(100)

    puts @warehouse.essentials_abilities
  end

  private

  # Read Essentials abilities.
  def read_abilities
    $phase_tracker.update_subphase(:subphase_supply_essentials_abilities)
    records = File.open(File.join($data.source_path, 'Data/abilities.dat'), 'rb') { |file| Marshal.load(file) }

    abilities = []
    records.each_value do |ability|
      abilities << {
        id: ability.instance_variable_get(:@id),
        real_name: ability.instance_variable_get(:@real_name),
        real_description: ability.instance_variable_get(:@real_description),
        flags: ability.instance_variable_get(:@flags),
        pbs_file_suffix: ability.instance_variable_get(:@pbs_file_suffix)
      }
    end

    @warehouse.essentials_abilities = abilities
  end
end
