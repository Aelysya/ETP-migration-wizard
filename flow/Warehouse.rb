# Class responsible for storing entities.
class Warehouse
  # Abilities in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_abilities
  # Abilities in the Studio project.
  # @return [Array<StudioAbility>]
  attr_accessor :studio_abilities
  # Types in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_types
  # Moves in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_moves
  # Items in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_items
  # Bestiaries in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_bestiaries
  # Creatures in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_creatures
  # Trainer Classes in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_trainer_classes
  # Trainers in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_trainers
  # Groups in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_groups
  # Maps in the Essentials project.
  # @return [Array<Hash>]
  attr_accessor :essentials_maps
end
