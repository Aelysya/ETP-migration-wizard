class Supply
  private

  # Read Essentials creatures.
  def read_creatures
    $phase_tracker.update_subphase(:subphase_supply_essentials_creatures)
    creatures = []

    records = File.open(File.join($data.source_path, 'Data/species.dat'), 'rb') { |file| Marshal.load(file) }
    records.each_value do |creature|
      creatures << {
        id: creature.instance_variable_get(:@id),
        species: creature.instance_variable_get(:@species),
        form: creature.instance_variable_get(:@form),
        real_name: creature.instance_variable_get(:@real_name),
        real_form_name: creature.instance_variable_get(:@real_form_name),
        real_category: creature.instance_variable_get(:@real_category),
        real_pokedex_entry: creature.instance_variable_get(:@real_pokedex_entry),
        types: creature.instance_variable_get(:@types) || [creature.instance_variable_get(:@type1), creature.instance_variable_get(:@type2)],
        pokedex_form: creature.instance_variable_get(:@pokedex_form),
        base_stats: creature.instance_variable_get(:@base_stats),
        evs: creature.instance_variable_get(:@evs),
        base_exp: creature.instance_variable_get(:@base_exp),
        growth_rate: creature.instance_variable_get(:@growth_rate),
        gender_ratio: creature.instance_variable_get(:@gender_ratio),
        catch_rate: creature.instance_variable_get(:@catch_rate),
        happiness: creature.instance_variable_get(:@happiness),
        moves: creature.instance_variable_get(:@moves),
        tutor_moves: creature.instance_variable_get(:@tutor_moves),
        egg_moves: creature.instance_variable_get(:@egg_moves),
        abilities: creature.instance_variable_get(:@abilities),
        hidden_abilities: creature.instance_variable_get(:@hidden_abilities),
        wild_item_common: creature.instance_variable_get(:@wild_item_common),
        wild_item_uncommon: creature.instance_variable_get(:@wild_item_uncommon),
        wild_item_rare: creature.instance_variable_get(:@wild_item_rare),
        egg_groups: creature.instance_variable_get(:@egg_groups),
        hatch_steps: creature.instance_variable_get(:@hatch_steps),
        incense: creature.instance_variable_get(:@incense),
        height: creature.instance_variable_get(:@height),
        weight: creature.instance_variable_get(:@weight),
        evolutions: creature.instance_variable_get(:@evolutions),
        mega_stone: creature.instance_variable_get(:@mega_stone),
        mega_move: creature.instance_variable_get(:@mega_move)
      }
    end

    @warehouse.essentials_creatures = creatures.uniq { |creature| creature.fetch(:id) }
    $phase_tracker.update_subprogress(60)
  end
end
