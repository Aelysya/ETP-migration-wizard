require 'fileutils'

# Class to log message to a console and log files.
class Logger
  # The console to which the log messages will be sent.
  # @return [Wx::TextCtrl]
  attr_accessor :console
  # Directory containing the log files.
  # @return [String]
  attr_accessor :log_directory

  # Initializes a new instance of the Logger class.
  # @param console [Wx::TextCtrl] The console to which the log messages will be sent.
  # @param log_directory [String] The directory containing the log files.
  def initialize
    @console = $interface.console
    timestamp = Time.now.strftime('%Y%m%d_%H%M%S')
    @log_directory = File.join($data.target_path, 'migration_logs', timestamp)
    FileUtils.mkdir_p(@log_directory)

    File.write(File.join(@log_directory, 'migration.log'), '', mode: 'wb')
    File.write(File.join(@log_directory, 'errors.log'), '', mode: 'wb')
  end

  # Logs an information message to the console.
  # @param message [String] The message to log.
  def log_info(message)
    @console.set_default_style(Wx::TextAttr.new(@console.foreground_colour))
    @console.append_text("[INFO] #{message}\n")
    @console.show_position(@console.last_position)

    File.write(File.join(@log_directory, 'migration.log'), "#{message}\n", mode: 'a')
  end

  # Logs an error message to the console and the log file.
  # @param message [String] The error message to log.
  def log_error(message)
    @console.set_default_style(Wx::TextAttr.new(Wx::RED))
    @console.append_text("[ERROR] #{message}\n")
    @console.show_position(@console.last_position)

    File.write(File.join(@log_directory, 'migration.log'), "#{message}\n", mode: 'a')
    File.write(File.join(@log_directory, 'errors.log'), "#{message}\n", mode: 'a')
  end
end
