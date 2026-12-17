# Class to log message to a console and log files.
class Logger
  # Directory containing the log files.
  # @return [String]
  attr_accessor :log_directory

  # Initializes a new instance of the Logger class.
  # @param messages [Queue] Messages waiting to be displayed in the console.
  def initialize(messages)
    @messages = messages
    timestamp = Time.now.strftime('%Y%m%d_%H%M%S')
    @log_directory = File.join($data.target_path, 'migration_logs', timestamp)
    FileUtils.mkdir_p(@log_directory)

    File.write(File.join(@log_directory, 'migration.log'), '', mode: 'wb')
    File.write(File.join(@log_directory, 'errors.log'), '', mode: 'wb')
  end

  # Logs an information message to the console.
  # @param message [String] The message to log.
  def log_info(message)
    @messages.push([:info, message])

    File.write(File.join(@log_directory, 'migration.log'), "#{message}\n", mode: 'a')
  end

  # Logs an error message to the console and the log file.
  # @param message [String] The error message to log.
  # @param exception [Exception] The exception that triggered the error if applicable.
  def log_error(message, exception: nil)
    @messages.push([:error, message])

    details = exception.full_message(highlight: false, order: :top).chomp
    message = format(Translation.for(:error), error: details)
    $stderr.write("#{message}\n")

    File.write(File.join(@log_directory, 'migration.log'), "#{message}\n", mode: 'a')
    File.write(File.join(@log_directory, 'errors.log'), "#{message}\n", mode: 'a')
  end
end
