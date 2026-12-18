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
    read_essentials_abilities
    read_essentials_types
    read_essentials_moves
    read_essentials_items
    read_essentials_bestiaries
    # read_essentials_creatures
    # read_essentials_trainer_classes
    # read_essentials_trainers
    # read_essentials_groups
    # read_essentials_maps
  end

  # Read Studio entities and store them in the Warehouse.
  def supply_studio
    read_studio_abilities
    read_studio_types
    read_studio_moves
    read_studio_items
    read_studio_bestiaries

    p @warehouse.essentials_bestiaries[0]
    p @warehouse.studio_bestiaries[0]
  end
end
