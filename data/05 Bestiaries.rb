# Class representing a creature of a bestiary.
BestiaryCreature = Struct.new(:symbol, :form)

class EssentialsBestiary
  # The id of this bestiary.
  # @return [Integer]
  attr_accessor :id
  # The bestiary's names across translations.
  # @return [Array<Hash>]
  attr_accessor :names
  # The bestiary's creatures
  # @return [Array<BestiaryCreature>]
  attr_accessor :creatures

  def initialize(id, names, creatures)
    @id = id
    @names = names
    @creatures = creatures
  end
end

class StudioBestiary
  # Raw Hash containing the bestiary's data.
  # @return [Hash]
  attr_accessor :hash
  # The original json filename where this bestiary comes from.
  # @return [String]
  attr_accessor :json_filename

  def initialize(hash, filename)
    @hash = hash
    @json_filename = filename
  end
end

class Supply
  private

  # Read Essentials bestiaries.
  def read_essentials_bestiaries
    $phase_tracker.update_subphase(:subphase_supply_essentials_bestiaries)
    dex_names = Settings.pokedex_names.map { |entry| Array(entry).first }
    species_records = File.open(File.join($data.source_path, 'Data/species.dat'), 'rb') { |file| Marshal.load(file) }
    bestiaries = []
    national_creatures = []

    species_records.each_value do |species|
      next unless species.instance_variable_get(:@form) == 0

      national_creatures << BestiaryCreature.new(species.instance_variable_get(:@id), 0)
    end

    national_names = Translation.find(dex_names.last || 'National Pokédex', 24)
    bestiaries << EssentialsBestiary.new(0, national_names, national_creatures)

    regional_names = dex_names[0...-1]
    regionals = File.open(File.join($data.source_path, 'Data/regional_dexes.dat'), 'rb') { |file| Marshal.load(file) }
    regionals.each_with_index do |bestiary, idx|
      creatures = bestiary.map do |creature|
        id, form = creature.to_s.split(/_(?=\d+\z)/, 2)
        BestiaryCreature.new(id.to_sym, form.to_i)
      end
      names = Translation.find(regional_names[idx] || 'Pokédex', 24)
      bestiaries << EssentialsBestiary.new(idx + 1, names, creatures)
    end

    @warehouse.essentials_bestiaries = bestiaries
    $phase_tracker.update_subprogress(50)
  end

  # Read Studio bestiaries.
  def read_studio_bestiaries
    $phase_tracker.update_subphase(:subphase_supply_studio_bestiaries)
    bestiaries = []

    Dir.glob(File.join($data.target_path, 'Data/Studio/dex', '*.json'), base: __dir__).each do |file|
      hash = JSON.load_file(file)
      bestiaries << StudioBestiary.new(hash, file)
    end

    @warehouse.studio_bestiaries = bestiaries
    $phase_tracker.update_subprogress(50)
  end
end
