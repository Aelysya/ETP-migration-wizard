require 'wx'

# The main interface of the migration wizard.
class Interface < Wx::Frame
  # The console output area for displaying log messages.
  # @return [Wx::TextCtrl]
  attr_accessor :console

  # Initializes a new instance of the Interface class.
  def initialize
    super(nil, title: Translation.for(:title))

    self.icons = Wx::IconBundle.new(File.expand_path('../assets/ETP.ico', __dir__))
    self.min_client_size = Wx::Size.new(640, 550)

    @panel = Wx::Panel.new(self)
    @layout = Wx::BoxSizer.new(Wx::VERTICAL)
    @running = false
    @rows = {}

    create_language_choice
    create_row(:source)
    add_essentials_version_choice
    create_row(:target)
    add_generation_choice
    create_controls

    @panel.sizer = @layout
    refresh_texts
    centre
  end

  # Refreshes the phase and subphase progress bars and labels.
  def refresh_progress
    @current_phase_label.label = Translation.for($phase_tracker.phase)
    @progress_bar.value = $phase_tracker.progress

    if $phase_tracker.phase == :phase_waiting_projects
      amount = $phase_tracker.progress / 50
      @progress_text.label = "#{amount}/2"
    elsif $phase_tracker.phase == :phase_wait_start
      @progress_text.label = '2/2'
    else
      @progress_text.label = "#{$phase_tracker.progress}/100"
    end

    subphase = $phase_tracker.subphase
    @subphase_label.label = subphase ? Translation.for(subphase) : ''
    @subprogress_text.label = subphase ? "#{$phase_tracker.subprogress}/100" : ''
    @subprogress_bar.value = subphase ? $phase_tracker.subprogress : 0
    @panel.layout
    @panel.update
  end

  private

  # Creates the language selection choice control.
  def create_language_choice
    @language_label = Wx::StaticText.new(@panel, label: Translation.for(:language))

    names = LANGUAGES.map { |language| Translation.for(:language_name, language) }
    @language = Wx::Choice.new(@panel, choices: names)
    @language.selection = LANGUAGES.index($data.language)

    line = Wx::BoxSizer.new(Wx::HORIZONTAL)
    line.add(@language_label, 0, Wx::ALIGN_CENTER_VERTICAL | Wx::RIGHT, 10)
    line.add(@language)
    @layout.add(line, 0, Wx::ALL, 10)

    evt_choice(@language.id) do
      $data.change_language(@language.selection)
      refresh_texts
    end
  end

  # Creates a row for selecting a project path.
  # @param key [Symbol] The key representing the type of project path (:source or :target).
  def create_row(key)
    new_row = ProjectPathRow.new(@panel, key)
    @rows[key] = new_row

    line = Wx::BoxSizer.new(Wx::HORIZONTAL)
    line.add(new_row.path, 1, Wx::ALIGN_CENTER_VERTICAL | Wx::RIGHT, 8)
    line.add(new_row.browse, 0, Wx::ALIGN_CENTER_VERTICAL)

    @layout.add(new_row.label, 0, Wx::LEFT | Wx::RIGHT, 10)
    @layout.add(line, 0, Wx::EXPAND | Wx::ALL, 10)
    status_flags = Wx::LEFT | Wx::RIGHT
    status_flags |= Wx::BOTTOM if key == :target
    @layout.add(new_row.status, 0, status_flags, 10)

    evt_button(new_row.browse.id) { choose_folder(key) }
  end

  # Adds the Essentials version choice below the source project row.
  def add_essentials_version_choice
    versions = MigrationData::ESSENTIALS_VERSIONS
    @essentials_version_label = Wx::StaticText.new(@panel, label: Translation.for(:essentials_version))
    @essentials_version_choice = Wx::Choice.new(@panel, choices: versions.map(&:to_s))
    @essentials_version_choice.selection = versions.index($data.essentials_version)

    line = Wx::BoxSizer.new(Wx::HORIZONTAL)
    line.add(@essentials_version_label, 0, Wx::ALIGN_CENTER_VERTICAL | Wx::RIGHT, 10)
    line.add(@essentials_version_choice)
    @layout.add(line, 0, Wx::LEFT | Wx::RIGHT | Wx::BOTTOM, 10)

    evt_choice(@essentials_version_choice.id) do
      $data.essentials_version = versions.fetch(@essentials_version_choice.selection)
    end
  end

  # Adds the Essentials version choice below the source project row.
  def add_generation_choice
    generations = MigrationData::GENERATIONS
    @generation_label = Wx::StaticText.new(@panel, label: Translation.for(:generation))
    @generation_choice = Wx::Choice.new(@panel, choices: generations.map(&:to_s))
    @generation_choice.selection = generations.index($data.generation)

    line = Wx::BoxSizer.new(Wx::HORIZONTAL)
    line.add(@generation_label, 0, Wx::ALIGN_CENTER_VERTICAL | Wx::RIGHT, 10)
    line.add(@generation_choice)
    @layout.add(line, 0, Wx::LEFT | Wx::RIGHT | Wx::BOTTOM, 10)

    evt_choice(@generation_choice.id) do
      $data.generation = generations.fetch(@generation_choice.selection)
    end
  end

  # Opens a directory dialog for the user to select a project folder.
  # @param key [Symbol] The key representing the type of project path (:source or :target).
  def choose_folder(key)
    previous = key == :source ? $data.source_path : $data.target_path

    Wx.DirDialog(self, Translation.for(key), previous, Wx::DD_DIR_MUST_EXIST) do |dialog|
      next unless dialog.show_modal == Wx::ID_OK

      if key == :source
        $data.source_path = dialog.path
      else
        $data.target_path = dialog.path
      end
      refresh_texts
    end
  end

  # Creates the start button, progress bars, and console output area.
  def create_controls
    @start_button = Wx::Button.new(@panel, label: Translation.for(:start))
    @console = Wx::TextCtrl.new(@panel, style: Wx::TE_MULTILINE | Wx::TE_READONLY | Wx::TE_RICH2)
    @console.min_size = Wx::Size.new(-1, 120)

    @layout.add(@start_button, 0, Wx::ALIGN_CENTER | Wx::ALL, 10)

    @current_phase_label, @progress_text, @progress_bar = create_progress_row
    @subphase_label, @subprogress_text, @subprogress_bar = create_progress_row
    @layout.add(@console, 1, Wx::EXPAND | Wx::ALL, 10)

    evt_button(@start_button.id) do
      $wizard.start
      @running = true
      refresh_texts
    end
  end

  # Adds a progress bar with its description on the left and its count on the right.
  def create_progress_row
    label = Wx::StaticText.new(@panel, label: '')
    count = Wx::StaticText.new(@panel, label: '')
    bar = Wx::Gauge.new(@panel, range: 100)

    line = Wx::BoxSizer.new(Wx::HORIZONTAL)
    line.add(label, 1, Wx::ALIGN_CENTER_VERTICAL | Wx::RIGHT, 10)
    line.add(count, 0, Wx::ALIGN_CENTER_VERTICAL)
    @layout.add(line, 0, Wx::EXPAND | Wx::ALL, 10)
    @layout.add(bar, 0, Wx::EXPAND | Wx::LEFT | Wx::RIGHT | Wx::BOTTOM, 10)
    [label, count, bar]
  end

  # Refreshes the interface texts based on the current language.
  def refresh_texts
    self.title = Translation.for(:title)
    @language_label.label = Translation.for(:language)
    @essentials_version_label.label = Translation.for(:essentials_version)
    @essentials_version_choice.enable(!@running)
    @rows.each_value do |row|
      row.refresh
      row.browse.enable(!@running)
    end
    @rows[:source].status.show(!$data.source_path.empty?)
    @language.enable(!@running)
    @start_button.label = Translation.for(:start)
    @start_button.enable(!@running && $data.projects_valid?)
    refresh_progress
  end

  # Represents a row in the project path selection interface.
  class ProjectPathRow
    # The color used to indicate a valid project path.
    # @return [Wx::Colour]
    VALID_COLOR = Wx::Colour.new(0, 115, 64)
    # The color used to indicate an invalid project path.
    # @return [Wx::Colour]
    INVALID_COLOR = Wx::Colour.new(176, 38, 48)

    # The key representing the type of project path (:source or :target)
    # @return [Symbol]
    attr_reader :key
    # Label of the row
    # @return [Wx::StaticText]
    attr_accessor :label
    # Text control for displaying the selected path
    # @return [Wx::TextCtrl]
    attr_accessor :path
    # Button for browsing folders
    # @return [Wx::Button]
    attr_accessor :browse
    # Label for displaying the status of the selected path
    # @return [Wx::StaticText]
    attr_accessor :status

    # Initializes a new instance of the ProjectPathRow class.
    # @param panel [Wx::Panel] The parent panel for the row.
    # @param key [Symbol] The key representing the type of project path (:source or :target).
    def initialize(panel, key)
      @key = key
      @label = Wx::StaticText.new(panel, label: Translation.for(@key))
      @path = Wx::TextCtrl.new(panel, style: Wx::TE_READONLY)
      @browse = Wx::Button.new(panel, label: Translation.for(:browse))
      @status = Wx::StaticText.new(panel, label: '')
    end

    # Refreshes the row's components based on the current language and project path.
    def refresh
      refresh_texts
      @path.change_value(project_path)
      refresh_status
    end

    private

    # Refreshes the text of the row's components based on the current language.
    def refresh_texts
      @label.label = Translation.for(@key)
      @browse.label = Translation.for(:browse)
    end

    # Retrieves the current project path based on the row's key.
    # @return [String] The project path for this row.
    def project_path
      return @key == :source ? $data.source_path : $data.target_path
    end

    # Refreshes the status of the project path based on its validity.
    def refresh_status
      return @status.label = '' if project_path.empty?

      folder_status = $data.folder_status(project_path, @key)
      valid = folder_status == :valid
      @status.foreground_colour = valid ? VALID_COLOR : INVALID_COLOR
      @status.label = Translation.for(folder_status)
    end
  end
end
