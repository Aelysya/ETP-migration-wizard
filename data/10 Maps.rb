class Supply
  private

  # Read Essentials maps.
  def read_maps
    $phase_tracker.update_subphase(:subphase_supply_essentials_maps)
    maps = []

    connections = File.open(File.join($data.source_path, 'Data/map_connections.dat'), 'rb') { |file| Marshal.load(file) }
    map_infos = File.open(File.join($data.source_path, 'Data/MapInfos.rxdata'), 'rb') { |file| Marshal.load(file) }
    records = File.open(File.join($data.source_path, 'Data/map_metadata.dat'), 'rb') { |file| Marshal.load(file) }
    fly_spots = read_fly_spots

    records.each_value do |map|
      id = map.instance_variable_get(:@id)
      map_rxdata = File.open(File.join($data.source_path, format('Data/Map%03d.rxdata', id)), 'rb') { |file| Marshal.load(file) }
      maps << {
        id: id,
        real_name: map.instance_variable_get(:@real_name) || map_infos[id].instance_variable_get(:@name),
        map_info_name: map_infos[id].instance_variable_get(:@name),
        outdoor_map: map.instance_variable_get(:@outdoor_map),
        announce_location: map.instance_variable_get(:@announce_location),
        position: map.instance_variable_get(:@town_map_position)&.drop(1),
        warp: fly_spots.fetch(id, nil),
        weather: map.instance_variable_get(:@weather),
        connections: connections.select { |connection| connection[0] == id },
        bgm_file: map_rxdata.instance_variable_get(:@bgm).instance_variable_get(:@name),
        bgm_volume: map_rxdata.instance_variable_get(:@bgm).instance_variable_get(:@volume),
        bgm_pitch: map_rxdata.instance_variable_get(:@bgm).instance_variable_get(:@pitch),
        bgs_file: map_rxdata.instance_variable_get(:@bgs).instance_variable_get(:@name),
        bgs_volume: map_rxdata.instance_variable_get(:@bgs).instance_variable_get(:@volume),
        bgs_pitch: map_rxdata.instance_variable_get(:@bgs).instance_variable_get(:@pitch)
      }
    end

    @warehouse.essentials_maps = maps
    $phase_tracker.update_subprogress(100)
  end

  # Read available Fly spots.
  def read_fly_spots
    regions = File.open(File.join($data.source_path, 'Data/town_map.dat'), 'rb') { |file| Marshal.load(file) }
    regions = regions.each_with_index.to_h { |region, id| [id, region] } if $data.essentials_version <= 20

    fly_spots = {}
    regions.each_value do |region|
      next unless region

      points = case $data.essentials_version
               when 19, 20 then region[2]
               when 21 then region.instance_variable_get(:@point)
               when 22 then region.instance_variable_get(:@points)
               end

      points&.each do |point|
        map_id, x, y = $data.essentials_version == 22 ? point[:fly_spot] : point[4, 3]
        next if map_id.nil? || x.nil? || y.nil?

        fly_spots[map_id] = [x, y]
      end
    end

    return fly_spots
  end
end
