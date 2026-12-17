class Supply
  private

  # Read Essentials trainer classes.
  def read_trainer_classes
    $phase_tracker.update_subphase(:subphase_supply_essentials_trainer_classes)
    trainer_classes = []

    records = File.open(File.join($data.source_path, 'Data/trainer_types.dat'), 'rb') { |file| Marshal.load(file) }
    records.each_value do |trainer_class|
      trainer_classes << {
        id: trainer_class.instance_variable_get(:@id),
        real_name: trainer_class.instance_variable_get(:@real_name),
        base_money: trainer_class.instance_variable_get(:@base_money),
        skill_level: trainer_class.instance_variable_get(:@skill_level),
        battle_BGM: trainer_class.instance_variable_get(:@battle_BGM),
        intro_BGM: trainer_class.instance_variable_get(:@intro_BGM) || trainer_class.instance_variable_get(:@intro_ME),
        victory_BGM: trainer_class.instance_variable_get(:@victory_BGM) || trainer_class.instance_variable_get(:@victory_ME),
        poke_ball: trainer_class.instance_variable_get(:@poke_ball)
      }
    end

    @warehouse.essentials_trainer_classes = trainer_classes.uniq { |trainer_class| trainer_class.fetch(:id) }
    $phase_tracker.update_subprogress(70)
  end
end
