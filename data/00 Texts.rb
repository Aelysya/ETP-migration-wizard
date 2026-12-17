class Supply
  # Read Essentials translations files.
  def read_text_files
    $texts = []
    return read_v19_v20_text_files if $data.essentials_version <= 20

    Dir.glob(File.join($data.source_path, 'Data/messages*core.dat')) do |file|
      File.open(file, 'rb') do |f|
        data = Marshal.load(f)
        file_path = file.downcase
        if file_path.include?('messages_core.dat') # English has no language code
          $texts << {
            lang: :en,
            text: data
          }
        else
          file_path.match(/messages(_.*)_core/) do |matchdata|
            $texts << {
              lang: matchdata[0][0, 2].to_sym,
              text: data
            }
          end
        end
      end
    end

    return

    Dir.glob(File.join($data.source_path, 'Data/messages*game.dat')) do |file|
      File.open(file, 'rb') do |f|
        data = Marshal.load(f)
        file_path = file.downcase
        if file_path.include?('messages_game.dat') # English has no language code
          $texts << {
            lang: :en,
            text: data
          }
        else
          $texts[1] = data if file_path.include?('_fr')
          $texts[2] = data if file_path.include?('_it')
          $texts[3] = data if file_path.include?('_de') || file_path.include?('_ge')
          $texts[4] = data if file_path.include?('_es')
          $texts[5] = data if file_path.include?('_ko')
          $texts[6] = data if file_path.include?('_ja') || file_path.include?('_jp')
        end
      end
    end
  end

  def read_v19_v20_text_files
    require_relative File.join($data.source_path, 'Data/Scripts/001_Settings.rb')
    files = ['messages.dat']

    Settings::LANGUAGES.each do |entry|
      files << entry[1]
    end

    files.each do |file|
      File.open(File.join($data.source_path, 'Data', file), 'rb') do |f|
        data = Marshal.load(f)
        file_path = file.downcase
        if file_path.include?('messages.dat') # English has no language code
          $texts << {
            lang: :en,
            text: data
          }
        else
          $texts << {
            lang: file_path[0, 2].to_sym,
            text: data
          }
        end
      end
    end
  end
end
