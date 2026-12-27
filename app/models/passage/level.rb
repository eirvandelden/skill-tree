# Rough reading level of a text on our own scale, 1 (easiest) to 8.
module Passage::Level
  AVI_LABELS = %w[M3 E3 M4 E4 M5 E5 M6 E6].freeze
  RANGE = (1..8)

  #: (String) -> Integer
  def self.suggest(text)
    sentences = text.split(/(?<=[.!?])\s+/).reject(&:blank?)
    words = text.scan(/\p{L}+/) #: Array[String]
    return RANGE.min if words.empty?

    raw = ((average_word_length(words) - 3.5) * 1.5) + ((words.size / sentences.size.to_f) - 5) * 0.25
    (raw.round + 1).clamp(RANGE.min, RANGE.max)
  end

  #: (Integer) -> String
  def self.avi_label(level)
    AVI_LABELS.fetch(level.clamp(RANGE.min, RANGE.max) - 1)
  end

  #: (Array[String]) -> Float
  def self.average_word_length(words)
    words.sum(&:length) / words.size.to_f
  end
  private_class_method :average_word_length
end
