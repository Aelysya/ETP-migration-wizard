class Supply
  private

  # Read Essentials groups.
  def read_groups
    $phase_tracker.update_subphase(:subphase_supply_essentials_groups)
    groups = []

    records = File.open(File.join($data.source_path, 'Data/encounters.dat'), 'rb') { |file| Marshal.load(file) }
    records.each_value do |group|
      group.instance_variable_get(:@types).each do |type, encounters|
        groups << {
          id: group.instance_variable_get(:@id),
          map: group.instance_variable_get(:@map),
          step_chances: group.instance_variable_get(:@step_chances)[type],
          type: type,
          encounters: encounters
        }
      end
    end

    @warehouse.essentials_groups = groups
    $phase_tracker.update_subprogress(90)
  end
end
