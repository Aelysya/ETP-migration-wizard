class EssentialsItem
  # The original Essentials item.
  # @return [GameData::Item]
  attr_accessor :hash
  # The item's names across translations.
  # @return [Array<Hash>]
  attr_accessor :names
  # The item's plural names across translations.
  # @return [Array<Hash>]
  attr_accessor :plural_names
  # The item's descriptions across translations.
  # @return [Array<Hash>]
  attr_accessor :descriptions
  # The icon of the item
  # @return [String]
  attr_accessor :icon

  def initialize(hash, names, plural_names, descriptions, icon)
    @hash = hash
    @names = names
    @plural_names = plural_names
    @descriptions = descriptions
    @icon = icon
  end
end

class StudioItem
  # Raw Hash containing the item's data.
  # @return [Hash]
  attr_accessor :hash
  # The original json filename where this item comes from.
  # @return [String]
  attr_accessor :json_filename
  # The icon of the item
  # @return [String]
  attr_accessor :icon

  def initialize(hash, filename, icon)
    @hash = hash
    @json_filename = filename
    @icon = icon
  end
end

class Supply
  private

  # Read Essentials items.
  def read_essentials_items
    $phase_tracker.update_subphase(:subphase_supply_essentials_items)
    records = File.open(File.join($data.source_path, 'Data/items.dat'), 'rb') { |file| Marshal.load(file) }
    records = records.values.uniq { |item| item.instance_variable_get(:@id) }
    items = []

    records.each do |item|
      v19_id = item.instance_variable_get(:@id_number) if $data.essentials_version == 19
      names = Translation.find(item.instance_variable_get(:@real_name), 7, v19_id: v19_id)
      plural_names = Translation.find(item.instance_variable_get(:@real_name_plural), 8, v19_id: v19_id)
      descriptions = Translation.find(item.instance_variable_get(:@real_description), 9, v19_id: v19_id)
      icon = File.join($data.source_path, 'Graphics/Items', item.instance_variable_get(:@id).to_s)
      items << EssentialsItem.new(item, names, plural_names, descriptions, icon)
    end

    @warehouse.essentials_items = items
    $phase_tracker.update_subprogress(40)
  end

  # Read Studio items.
  def read_studio_items
    $phase_tracker.update_subphase(:subphase_supply_studio_items)
    items = []

    Dir.glob(File.join($data.target_path, 'Data/Studio/items', '*.json'), base: __dir__).each do |file|
      hash = JSON.load_file(file)
      icon = File.join($data.target_path, 'graphics/icons', hash['icon'])
      items << StudioItem.new(hash, file, icon)
    end

    @warehouse.studio_items = items
    $phase_tracker.update_subprogress(40)
  end
end
