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
    $phase_tracker.update_subprogress(10)

    puts @warehouse.essentials_abilities
  end

  private

  # Read Essentials abilities.
  def read_abilities
    $phase_tracker.update_subphase(:subphase_supply_essentials_abilities)
    # $interface.refresh_progress

    File.open(File.join($data.source_path, 'Data/abilities.dat'), 'rb') do |f|
      @warehouse.essentials_abilities = Marshal.load(f)
    end
  end
end
