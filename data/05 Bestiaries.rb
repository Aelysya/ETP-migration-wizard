class Supply
  private

  # Read Essentials bestiaries.
  def read_bestiaries
    $phase_tracker.update_subphase(:subphase_supply_essentials_bestiaries)
    bestiaries = []

    species = File.open(File.join($data.source_path, 'Data/species.dat'), 'rb') { |file| Marshal.load(file) }
    national_creatures = []
    species.each_value do |species|
      next unless species.instance_variable_get(:@form) == 0

      national_creatures << species.instance_variable_get(:@id)
    end

    bestiaries << {
      id: 0,
      creatures: national_creatures
    }

    regionals = File.open(File.join($data.source_path, 'Data/regional_dexes.dat'), 'rb') { |file| Marshal.load(file) }
    regionals.each_with_index do |bestiary, idx|
      bestiaries << {
        id: idx + 1,
        creatures: bestiary
      }
    end

    @warehouse.essentials_bestiaries = bestiaries
    $phase_tracker.update_subprogress(50)
  end
end
