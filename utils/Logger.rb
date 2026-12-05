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
    log(message, 'INFO', 'migration.log')
  end

  # Logs an error message to the console and the log file.
  # @param message [String] The error message to log.
  def log_error(message)
    log(message, 'ERROR', 'errors.log')
  end

  private

  # Logs a message to the console and a specified log file.
  # @param message [String] The message to log.
  # @param level [String] The log level (e.g., 'INFO', 'ERROR').
  # @param file [String] The name of the log file to write to.
  def log(message, level, file)
    colour = level == 'ERROR' ? Wx::RED : @console.foreground_colour
    @console.set_default_style(Wx::TextAttr.new(colour))
    @console.append_text("[#{level}] #{message}\n")
    @console.show_position(@console.last_position)

    File.write(File.join(@log_directory, file), "#{message}\n", mode: 'a')
  end
end
