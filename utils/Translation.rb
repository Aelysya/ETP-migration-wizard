# List of available languages
# @return [Array<Symbol>]
LANGUAGES = %i[en fr]

# Utility module for text methods.
module Translation
  # The catalog of localized texts loaded from a JSON file.
  # @return [Hash]
  CATALOG = JSON.parse(File.read(File.join(__dir__, 'messages.json'), encoding: 'UTF-8'))

  class << self
    # Retrieves a localized text based on its key.
    # @param key [String, Symbol] The key of the text to retrieve.
    # @param language [Symbol] The language of the text.
    # @return [String] The localized text.
    def for(key, language = $data.language)
      return CATALOG.fetch(language.to_s).fetch(key.to_s)
    end

    # Find translations for a given text in Essentials files.
    # @param text [String] the text to look for.
    # @param section [Integer]
    # @return [Array<String>] a list of translations
    def find(text, section)
      texts = []
      $texts.each do |file|
        next if file[section].nil?

        texts << {
          lang: lang,
          text: (file[section][text].nil? ? text : file[section][text])
        }
      end

      return texts
    end
  end
end
