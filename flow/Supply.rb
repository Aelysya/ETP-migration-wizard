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
    $phase_tracker.update_phase(:phase_supply_essentials)
    $interface.refresh_progress
    $logger.log_info(Translation.for(:phase_supply_essentials))
  end

  private

  def prospect_essentials
    $phase_tracker.update_subphase(:subphase_supply_essentials_prospect)
    $interface.refresh_progress
    $logger.log_info(Translation.for(:subphase_supply_essentials_prospect))


  end

  # Get the list of existing entities in a specified directory for comparison purposes
  # @param directory [String] directory where to list the entities
  # @return the list of existing entities
  def read_existing_entities(directory)
    File.open(File.join($data.source_path, 'Data/abilities.dat'), 'rb') do |f|
      data = Marshal.load(f)

      i = 0
      data.each_value do |ability|

      end
    end
  end
end
