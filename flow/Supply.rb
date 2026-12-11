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

  # Read Essentials entities and store them in the Warehouse.
  def supply_essentials
    read_abilities
    read_types
    read_moves

    puts @warehouse.essentials_moves
  end
end
