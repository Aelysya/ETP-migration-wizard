require_relative 'Interface'

folders = %w[data migrations flow utils]
folders.each do |folder|
  Dir.glob(File.join(folder, '*.rb')).each do |file|
    require_relative file
  end
end

$data = MigrationData.new
Wx::App.run { Interface.new.show }
