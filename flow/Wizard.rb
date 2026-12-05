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
    return Translation.for(:migration_error) unless double_check_projects

    # Scripts.dump
    return Translation.for(:migration_error) unless read_essentials_entities



    $logger.log_info(Translation.for(:migration_completed))
  end

  private

  # Double-checks the validity of the source and target project paths before starting the migration.
  def double_check_projects
    $phase_tracker.update_phase(:phase_double_check_projects)
    $interface.refresh_progress
    $logger.log_info(Translation.for(:phase_double_check_projects))

    source_status = $data.folder_status($data.source_path, :source)
    target_status = $data.folder_status($data.target_path, :target)

    source_status == :valid ? $logger.log_info(Translation.for(:source_valid)) : $logger.log_error(Translation.for(:source_invalid))
    target_status == :valid ? $logger.log_info(Translation.for(:target_valid)) : $logger.log_error(Translation.for(:target_invalid))

    return source_status && target_status
  end

  # Read Essentials entities from the source project and store them.
  def read_essentials_entities
    @supply.supply_essentials

    return true
  end
end
