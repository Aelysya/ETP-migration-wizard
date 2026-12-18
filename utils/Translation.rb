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
    # @param text [String] The source text.
    # @param section [Integer] The Essentials message section.
    # @param v19_id [Integer, nil] Id used to find a text in v19 Essentials.
    # @return [Array<Hash>] The available translations, or the source text as a fallback.
    def find(text, section, v19_id: nil)
      key = text&.gsub(/^\s+/, '')&.gsub(/\s+$/, '')&.gsub(/\s{2,}/, ' ')

      translations = $texts.filter_map do |language, catalog|
        messages = catalog[section]
        translated_text = case messages
                          when Array then messages[v19_id] if v19_id
                          when Hash then messages[key] if key
                          end

        { lang: language, text: translated_text } if translated_text && translated_text != ''
      end

      return [{ lang: :en, text: text }] if translations.empty? && text

      return translations
    end
  end
end
