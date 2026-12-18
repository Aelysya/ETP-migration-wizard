class EssentialsType
  # The original Essentials type.
  # @return [GameData::Type]
  attr_accessor :hash
  # The type's names across translations.
  # @return [Array<Hash>]
  attr_accessor :names

  def initialize(hash, names)
    @hash = hash
    @names = names
  end
end

class StudioType
  # Raw Hash containing the type's data.
  # @return [Hash]
  attr_accessor :hash
  # The original json filename where this type comes from.
  # @return [String]
  attr_accessor :json_filename

  def initialize(hash, filename)
    @hash = hash
    @json_filename = filename
  end
end

class Supply
  private

  # Read Essentials types.
  def read_essentials_types
    $phase_tracker.update_subphase(:subphase_supply_essentials_types)
    records = File.open(File.join($data.source_path, 'Data/types.dat'), 'rb') { |file| Marshal.load(file) }
    records = records.values.uniq { |type| type.instance_variable_get(:@id) }
    types = []

    records.each do |type|
      v19_id = type.instance_variable_get(:@id_number) if $data.essentials_version == 19
      names = Translation.find(type.instance_variable_get(:@real_name), 12, v19_id: v19_id)
      types << EssentialsType.new(type, names)
    end

    @warehouse.essentials_types = types
    $phase_tracker.update_subprogress(20)
  end

  # Read Studio types.
  def read_studio_types
    $phase_tracker.update_subphase(:subphase_supply_studio_types)
    types = []

    Dir.glob(File.join($data.target_path, 'Data/Studio/types', '*.json'), base: __dir__).each do |file|
      hash = JSON.load_file(file)
      types << StudioType.new(hash, file)
    end

    @warehouse.studio_types = types
    $phase_tracker.update_subprogress(20)
  end
end
