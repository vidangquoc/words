class Word < ApplicationRecord
end

class << Word
  
  def insert_words_from_text(text)
    words = self.parse_and_count(text)
    words.each_pair do |word, count|
      word_obj = Word.find_by content: word
      if(word_obj.nil?)
        Word.create content: word, frequency: count
      else
        word_obj.frequency = word_obj.frequency + count
        word_obj.save!
      end
    end
  end
  
  def parse_and_count(text)
    count_words = {}
    self.parse(text).each do |word|
      if(count_words[word].nil?)
        count_words[word] = 1
      else
        count_words[word] += 1
      end
    end
    count_words
  end
  
  def parse(text)
    text.split(/[^A-Za-z\-]+/).map(&:strip).map(&:downcase).select{|w| w != ''};
  end
  
end

print Word.insert_words_from_text("I love her more than my step-mom. I hate him")
