class Supply
  private

  # Read Essentials Trainers.
  def read_trainers
    $phase_tracker.update_subphase(:subphase_supply_essentials_trainers)
    trainers = []

    records = File.open(File.join($data.source_path, 'Data/trainers.dat'), 'rb') { |file| Marshal.load(file) }
    show = true
    records.each_value do |trainer|
      if show
        p trainer
        show = false
      end
      trainers << {
        id: trainer.instance_variable_get(:@id),
        trainer_type: trainer.instance_variable_get(:@trainer_type),
        real_name: trainer.instance_variable_get(:@real_name),
        items: trainer.instance_variable_get(:@items),
        real_lose_text: trainer.instance_variable_get(:@real_lose_text),
        pokemon: trainer.instance_variable_get(:@pokemon)
      }
    end

    @warehouse.essentials_trainers = trainers.uniq { |trainer| trainer.fetch(:id) }
    $phase_tracker.update_progress(80)
  end
end
