class Supply
  # Read Essentials translation files.
  def read_text_files
    $texts = {}
    $data.essentials_version <= 20 ? read_v19_v20_text_files : read_v21_v22_text_files
  end

  private

  # Read Essentials translation files in v19 or v20.
  def read_v19_v20_text_files
    languages = Settings::LANGUAGES

    $texts[:en] = File.open(File.join($data.source_path, 'Data/messages.dat'), 'rb') { |file| Marshal.load(file) }

    languages.each do |entry|
      filename = entry[1]
      $texts[filename[0, 2].to_sym] = File.open(File.join($data.source_path, 'Data', filename), 'rb') { |file| Marshal.load(file) }
    end
  end

  # Read Essentials translation files in v21 or v22.
  def read_v21_v22_text_files
    directory = File.join($data.source_path, 'Data')
    %w[core game].each do |kind|
      Dir.glob("messages{,_*}_#{kind}.dat", base: directory) do |filename|
        locale = filename.downcase[/\Amessages_(.+)_#{kind}\.dat\z/, 1] || 'en'
        catalog = ($texts[locale[0, 2].to_sym] ||= [])

        Marshal.load(File.binread(File.join(directory, filename))).each_with_index do |section, index|
          next if section.nil? || section.empty?

          existing_section = catalog[index]
          if index == 24 && existing_section.is_a?(Hash) && section.is_a?(Hash)
            catalog[index] = existing_section.merge(section)
          else
            catalog[index] = section
          end
        end
      end
    end
  end
end
