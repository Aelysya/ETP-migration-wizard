class MigrationData
  ESSENTIALS_VERSIONS = [19, 20, 21, 22]
  GENERATIONS = [7, 8, 9]

  # The path to the Essentials project folder
  # @return [String]
  attr_accessor :source_path
  # The path to the PSDK project folder
  # @return [String]
  attr_accessor :target_path
  # The currently selected language
  # @return [Symbol]
  attr_accessor :language
  # The selected Essentials version
  # @return [Integer]
  attr_accessor :essentials_version
  # The selected generation
  # @return [Integer]
  attr_accessor :generation

  # Create a new instance of MigrationData.
  def initialize
    @source_path = ''
    @target_path = ''
    @language = :en
    @essentials_version = 22
    @generation = 9
  end

  # Changes the current language to a new one.
  # @param new_language [Symbol] The new language to set.
  def change_language(new_language)
    @language = LANGUAGES.fetch(new_language)
  end

  # Checks the status of a given folder path.
  # @param path [String] The folder path to check.
  # @param type [Symbol] The type of project (:source or :target).
  # @return [Symbol] The status of the folder (:valid, :missing, :invalid_source, :invalid_target).
  def folder_status(path, type)
    return :missing unless File.directory?(path)

    case type
    when :source
      return :invalid_source unless File.file?(File.join(path, 'Game.ini')) && File.file?(File.join(path, 'Data/species.dat'))
    when :target
      return :invalid_target unless File.file?(File.join(path, 'project.studio'))
    end

    return :valid
  end

  # Verifies if both the source and target project paths are valid.
  # @return [Boolean] True if both paths are valid, false otherwise.
  def projects_valid?
    source_valid = $data.folder_status($data.source_path, :source) == :valid
    target_valid = $data.folder_status($data.target_path, :target) == :valid

    valid = 0
    valid += 1 if source_valid
    valid += 1 if target_valid

    if valid < 2
      $phase_tracker.update_phase(:phase_waiting_projects)
      $phase_tracker.update_progress(valid * 50)
    else
      $phase_tracker.update_phase(:phase_wait_start)
      $phase_tracker.update_progress(100)
    end

    return source_valid && target_valid
  end
end
