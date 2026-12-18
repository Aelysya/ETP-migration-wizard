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
  # @param messages [Queue] Messages waiting to be displayed in the console.
  # @return [String, nil] The failure message, if the migration failed.
  def start(messages)
    $logger = Logger.new(messages)
    $phase_tracker.logger = $logger

    $phase_tracker.update_phase(:phase_double_check_projects)
    return Translation.for(:migration_error) unless double_check_projects

    unless $debug
      $phase_tracker.update_phase(:phase_preparing_studio_project)
      return Translation.for(:migration_error) unless download_datapack
      return Translation.for(:migration_error) unless apply_datapack
    end

    $phase_tracker.update_phase(:phase_dump_scripts)
    return Translation.for(:migration_error) unless dump_scripts

    $phase_tracker.update_phase(:phase_supply)
    return Translation.for(:migration_error) unless read_entities

    $logger.log_info(Translation.for(:migration_completed))
    return nil
  ensure
    $phase_tracker.logger = nil
  end

  private

  # Double-checks the validity of the source and target project paths before starting the migration.
  # @return [Boolean] whether the method process was successful.
  def double_check_projects
    source_valid = $data.folder_status($data.source_path, :source) == :valid
    target_valid = $data.folder_status($data.target_path, :target) == :valid

    source_valid ? $logger.log_info(Translation.for(:source_valid)) : $logger.log_error(Translation.for(:source_invalid))
    target_valid ? $logger.log_info(Translation.for(:target_valid)) : $logger.log_error(Translation.for(:target_invalid))

    return source_valid && target_valid
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message), exception: e)
    return false
  end

  # Dump the scripts of the Essentials project.
  # @return [Boolean] whether the method process was successful.
  def dump_scripts
    Scripts.dump
    require_relative File.join($data.source_path, 'Data/Scripts/001_Settings.rb')

    return true
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message), exception: e)
    return false
  end

  # Download a datapack in the target project.
  # @return [Boolean] whether the method process was successful.
  def download_datapack
    $phase_tracker.update_subphase(:subphase_downloading_datapack)

    url = DATAPACK_URLS[$data.generation]
    local_archive = File.join($data.target_path, 'datapack.zip')
    total_bytes = 0

    save_total = proc do |size|
      total_bytes = size.to_i
    end

    show_progress = proc do |received_bytes|
      $phase_tracker.update_subprogress(received_bytes * 100 / total_bytes) if total_bytes > 0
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

    $phase_tracker.update_progress(50)
    return true
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message), exception: e)
    return false
  end

  # Apply the datapack on the target project.
  # @return [Boolean] whether the method process was successful.
  def apply_datapack
    $phase_tracker.update_subphase(:subphase_applying_datapack)

    target_path = $data.target_path
    local_archive = File.join(target_path, 'datapack.zip')

    Zip::File.open(local_archive) do |zip|
      total_entries = zip.size

      zip.each_with_index do |entry, index|
        entry.extract(
          destination_directory: target_path,
          create_parent_directories: true
        ) { true }

        $phase_tracker.update_subprogress((index + 1) * 100 / total_entries)
      end
    end

    $phase_tracker.update_progress(100)
    return true
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message), exception: e)
    return false
  end

  # Read Essentials entities from the source project and store them.
  # @return [Boolean] whether the method process was successful.
  def read_text_files
    $phase_tracker.update_phase(:subphase_supply_essentials)
    @supply.supply_essentials
    $phase_tracker.update_phase(:subphase_supply_studio, progress: 50)
    @supply.supply_studio

    return true
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message), exception: e)
    return false
  end

  # Read entities from the projects and store them.
  # @return [Boolean] whether the method process was successful.
  def read_entities
    $phase_tracker.update_subphase(:subphase_text_files)
    @supply.read_text_files
    $phase_tracker.update_progress(33)

    $phase_tracker.update_subphase(:subphase_supply_essentials)
    @supply.supply_essentials
    $phase_tracker.update_progress(66)

    $phase_tracker.update_subphase(:subphase_supply_studio)
    @supply.supply_studio
    $phase_tracker.update_progress(100)

    return true
  rescue Exception => e
    $logger.log_error(format(Translation.for(:error), error: e.message), exception: e)
    return false
  end
end
