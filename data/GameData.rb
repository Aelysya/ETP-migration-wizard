# Dummy modules and classes allowing the wizard to read .dat files.
module GameData
  class Ability
  end

  class Type
  end

  class Move
  end

  class Item
  end

  class Species
  end

  class TrainerType
  end

  class Trainer
  end

  class Encounter
  end

  class MapMetadata
  end

  class TownMap
  end
end

module RPG
  class MapInfo
  end

  class Map
  end

  class AudioFile
  end

  class Event
    class Page
      class Condition
      end

      class Graphic
      end
    end
  end

  class EventCommand
  end

  class MoveRoute
  end

  class MoveCommand
  end
end

class Table
  def self._load(_)
    return
  end
end

class Tone
  def self._load(_)
    return
  end
end

class Color
  def self._load(_)
    return
  end
end

class OrderedHash
  def self._load(payload)
    keys, values = Marshal.load(payload)
    return keys.zip(values).to_h
  end
end
