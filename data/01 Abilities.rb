class EssentialsAbility
  # The original Essentials ability.
  # @return [GameData::Ability]
  attr_accessor :hash
  # The ability's names across translations.
  # @return [Array<Hash>]
  attr_accessor :names
  # The ability's descriptions across translations.
  # @return [Array<Hash>]
  attr_accessor :descriptions

  def initialize(hash, names, descriptions)
    @hash = hash
    @names = names
    @descriptions = descriptions
  end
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
    records = records.values.uniq { |ability| ability.instance_variable_get(:@id) }
    abilities = []

    records.each do |ability|
      v19_id = ability.instance_variable_get(:@id_number) if $data.essentials_version == 19
      names = Translation.find(ability.instance_variable_get(:@real_name), 10, v19_id: v19_id)
      descriptions = Translation.find(ability.instance_variable_get(:@real_description), 11, v19_id: v19_id)
      abilities << EssentialsAbility.new(ability, names, descriptions)
    end

    @warehouse.essentials_abilities = abilities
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
