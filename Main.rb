folders = %w[data migrations flow utils]
folders.each do |folder|
  Dir.glob(File.join(folder, '*.rb')).each do |file|
    require_relative file
  end
end

$data = MigrationData.new
$phase_tracker = PhaseTracker.new
$wizard = Wizard.new
Wx::App.run do
  $interface = Interface.new
  $interface.show
end
