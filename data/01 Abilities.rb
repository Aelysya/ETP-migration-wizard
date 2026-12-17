class EssentialsAbility
  # Raw Hash containing the ability's data.
  # @return [Hash]
  attr_accessor :hash
  attr_accessor :names
  attr_accessor :descriptions

end

class StudioAbility
  # Raw Hash containing the ability's data.
  # @return [Hash]
  attr_accessor :hash
  # The original json filename where this ability comes from.
  # @return [String]
  attr_accessor :json_filename

  def initialize(hash, filename)
    @hash = hash
    @json_filename = filename
  end
end

class Supply
  private

  # Read Essentials abilities.
  def read_essentials_abilities
    $phase_tracker.update_subphase(:subphase_supply_essentials_abilities)
    records = File.open(File.join($data.source_path, 'Data/abilities.dat'), 'rb') { |file| Marshal.load(file) }

    abilities = []
    records.each_value do |ability|
      names = Translation.find(ability.instance_variable_get(:@real_name), 10)
      descriptions = Translation.find(ability.instance_variable_get(:@real_description), 11)
      new_ability = EssentialsAbility.new(ability, names, descriptions)
      abilities << new_ability
      # {
      #   id: ability.instance_variable_get(:@id),
      #   real_name: ability.instance_variable_get(:@real_name),
      #   real_description: ability.instance_variable_get(:@real_description)
      # }
    end

    @warehouse.essentials_abilities = abilities.uniq { |ability| ability.hash.fetch(:id) }
    $phase_tracker.update_subprogress(10)
  end

  # Read Studio abilities.
  def read_studio_abilities
    $phase_tracker.update_subphase(:subphase_supply_studio_abilities)
    abilities = []

    Dir.glob(File.join($data.target_path, 'Data/Studio/abilities', '*.json'), base: __dir__).each do |file|
      hash = JSON.load_file(file)
      abilities << StudioAbility.new(hash, file)
    end

    @warehouse.studio_abilities = abilities
    $phase_tracker.update_subprogress(10)
  end
end
