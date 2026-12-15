# Wizard class managing the migration process.
class Wizard
  # The Supply instance for reading entities.
  # @return [Supply]
  attr_accessor :supply
  # The Warehouse instance for storing entities.
  # @return [Warehouse]
  attr_accessor :warehouse
  # The Factory instance for transforming entities.
  # @return [Factory]
  attr_accessor :factory

  # Initializes the Wizard instance.
  def initialize
    @warehouse = Warehouse.new
    @supply = Supply.new(@warehouse)
    @factory = Factory.new(@warehouse, @supply)
  end

  # Starts the migration process.
  def start
    $logger = Logger.new
    $phase_tracker.logger = $logger
    return Translation.for(:migration_error) unless double_check_projects
    return Translation.for(:migration_error) unless download_datapack
    # return Translation.for(:migration_error) unless prepare_studio_project
    # Might be useless
    # return Translation.for(:migration_error) unless dump_scripts
    return Translation.for(:migration_error) unless read_essentials_entities

    $logger.log_info(Translation.for(:migration_completed))
  end

  private

  # Double-checks the validity of the source and target project paths before starting the migration.
  # @return [Boolean] whether the method process was successful.
  def double_check_projects
    $phase_tracker.update_phase(:phase_double_check_projects)

    source_valid = $data.folder_status($data.source_path, :source) == :valid
    target_valid = $data.folder_status($data.target_path, :target) == :valid

    source_valid ? $logger.log_info(Translation.for(:source_valid)) : $logger.log_error(Translation.for(:source_invalid))
    target_valid ? $logger.log_info(Translation.for(:target_valid)) : $logger.log_error(Translation.for(:target_invalid))

    return source_valid && target_valid
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message))
    return false
  end

  # Dump the scripts of the Essentials project.
  # @return [Boolean] whether the method process was successful.
  def dump_scripts
    $phase_tracker.update_phase(:phase_dump_scripts)

    Scripts.dump

    return true
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message))
    return false
  end

  # Download a datapack in the target project for data reference.
  # @return [Boolean] whether the method process was successful.
  def download_datapack
    $phase_tracker.update_phase(:phase_downloading_datapack)

    url = DATAPACK_URLS[$data.generation]
    local_archive = File.join($data.target_path, 'datapack.zip')
    total_bytes = 0

    save_total = proc do |size|
      total_bytes = size.to_i
    end

    show_progress = proc do |received_bytes|
      $phase_tracker.update_progress(received_bytes * 100 / total_bytes) if total_bytes > 0
    end

    URI.parse(url).open(
      'rb',
      open_timeout: 10,
      read_timeout: 60,
      content_length_proc: save_total,
      progress_proc: show_progress
    ) do |download|
      IO.copy_stream(download, local_archive)
    end

    return true
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message))
    return false
  end

  # Read Essentials entities from the source project and store them.
  # @return [Boolean] whether the method process was successful.
  def read_essentials_entities
    $phase_tracker.update_phase(:phase_supply_essentials)

    @supply.supply_essentials

    return true
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message))
    return false
  end
end
