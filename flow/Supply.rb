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
    read_items
    read_bestiaries
    read_creatures
    read_trainer_classes
    read_trainers
    read_groups
    read_maps

    puts @warehouse.essentials_maps
  end
end
