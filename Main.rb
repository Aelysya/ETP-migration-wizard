require 'open-uri'
require 'zlib'
require 'zip'
require 'wx'
require 'json'
require 'fileutils'

folders = %w[entities flow utils]
folders.each do |folder|
  Dir.glob(File.join(folder, '*.rb'), base: __dir__).each do |file|
    require_relative file
  end
end

$data = MigrationData.new
$debug = false
unless ARGV.empty?
  version = Integer(ARGV.shift, 10, exception: false)
  versions = MigrationData::ESSENTIALS_VERSIONS
  abort "Usage: ruby Main.rb [#{versions.join('|')}]" unless versions.include?(version)

  $data.essentials_version = version
  $data.source_path = File.expand_path("../Essentials v#{version}", __dir__)
  $data.target_path = File.expand_path('../ETP test project', __dir__)

  $debug = true
end

$phase_tracker = PhaseTracker.new
$wizard = Wizard.new
Wx::App.run do
  $interface = Interface.new
  $interface.show
end
