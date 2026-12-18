class EssentialsMove
  # The original Essentials move.
  # @return [GameData::Move]
  attr_accessor :hash
  # The move's names across translations.
  # @return [Array<Hash>]
  attr_accessor :names
  # The move's descriptions across translations.
  # @return [Array<Hash>]
  attr_accessor :descriptions

  def initialize(hash, names, descriptions)
    @hash = hash
    @names = names
    @descriptions = descriptions
  end
end

class StudioMove
  # Raw Hash containing the move's data.
  # @return [Hash]
  attr_accessor :hash
  # The original json filename where this move comes from.
  # @return [String]
  attr_accessor :json_filename

  def initialize(hash, filename)
    @hash = hash
    @json_filename = filename
  end
end

class Supply
  private

  # Read Essentials moves.
  def read_essentials_moves
    $phase_tracker.update_subphase(:subphase_supply_essentials_moves)
    records = File.open(File.join($data.source_path, 'Data/moves.dat'), 'rb') { |file| Marshal.load(file) }
    records = records.values.uniq { |move| move.instance_variable_get(:@id) }
    moves = []

    records.each do |move|
      v19_id = move.instance_variable_get(:@id_number) if $data.essentials_version == 19
      names = Translation.find(move.instance_variable_get(:@real_name), 5, v19_id: v19_id)
      descriptions = Translation.find(move.instance_variable_get(:@real_description), 6, v19_id: v19_id)
      moves << EssentialsMove.new(move, names, descriptions)
    end

    @warehouse.essentials_moves = moves
    $phase_tracker.update_subprogress(30)
  end

  # Read Studio moves.
  def read_studio_moves
    $phase_tracker.update_subphase(:subphase_supply_studio_moves)
    moves = []

    Dir.glob(File.join($data.target_path, 'Data/Studio/moves', '*.json'), base: __dir__).each do |file|
      hash = JSON.load_file(file)
      moves << StudioType.new(hash, file)
    end

    @warehouse.studio_moves = moves
    $phase_tracker.update_subprogress(30)
  end
end
