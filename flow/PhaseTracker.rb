# Class to track the current phase and progress of the migration.
class PhaseTracker
  # Latest phase, subphase, progress, and subprogress for the interface.
  # @return [Array]
  attr_reader :snapshot
  # Logger for the current migration.
  # @return [Logger, nil]
  attr_writer :logger

  # Initializes a new instance of the PhaseTracker class.
  def initialize
    @phase = :phase_waiting_projects
    @subphase = nil
    @progress = 0
    @subprogress = 0
    publish_progress
  end

  # Updates the current phase and logs it during migration.
  # @param new_phase [Symbol] The new phase to set.
  def update_phase(new_phase)
    @phase = new_phase
    @subphase = nil
    @progress = 0
    @subprogress = 0

    @logger&.log_info(Translation.for(new_phase))
    publish_progress
  end

  # Updates the current subphase and logs it during migration.
  # @param new_subphase [Symbol, nil] The new subphase to set.
  def update_subphase(new_subphase)
    @subphase = new_subphase
    @subprogress = 0

    @logger&.log_info(Translation.for(new_subphase)) if new_subphase
    publish_progress
  end

  # Updates the progress of the current phase.
  # @param new_progress [Integer] The new progress value (0 to 100).
  def update_progress(new_progress)
    progress = new_progress.clamp(0, 100)
    return if @progress == progress

    @progress = progress
    publish_progress
  end

  # Updates the subprogress of the current subphase.
  # @param new_progress [Integer] The new subprogress value (0 to 100).
  def update_subprogress(new_subprogress)
    subprogress = new_subprogress.clamp(0, 100)
    return if @subprogress == subprogress

    @subprogress = subprogress
    publish_progress
  end

  private

  def publish_progress
    @snapshot = [@phase, @subphase, @progress, @subprogress].freeze
  end
end
