class Supply
  private

  # Read Essentials items.
  def read_items
    $phase_tracker.update_subphase(:subphase_supply_essentials_items)
    records = File.open(File.join($data.source_path, 'Data/items.dat'), 'rb') { |file| Marshal.load(file) }

    items = []
    records.each_value do |item|
      items << {
        id: item.instance_variable_get(:@id),
        real_name: item.instance_variable_get(:@real_name),
        real_name_plural: item.instance_variable_get(:@real_name_plural),
        real_description: item.instance_variable_get(:@real_description),
        pocket: item.instance_variable_get(:@pocket),
        price: item.instance_variable_get(:@price),
        field_use: item.instance_variable_get(:@field_use),
        battle_use: item.instance_variable_get(:@battle_use),
        move: item.instance_variable_get(:@move),
        type: item.instance_variable_get(:@type),
        flags: item.instance_variable_get(:@flags),
        consumable: item.instance_variable_get(:@consumable)
      }
    end

    @warehouse.essentials_items = items.uniq { |item| item.fetch(:id) }
    $phase_tracker.update_subprogress(40)
  end
end
