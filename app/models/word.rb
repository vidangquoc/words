# encoding=utf-8

class Word < ApplicationRecord
  def correct_pron(new_pron = nil)
    new_pron = self.pronunciation if new_pron.nil?
    corrected_pron = Word.correct_pronunciation(new_pron)
    self.update_attributes pronunciation: new_pron, corrected_pronunciation: corrected_pron, is_pronunciation_corrected: true
  end
end

class << Word
  
  def fetch_pronunciation_for_words
    
    word = Word.find_by(pronunciation_fetched: false)
    
    while !word.nil?
      pros = WordPronunciation.fetch_for(word.content)
      word.update_attributes({
                               pronunciation: pros[:valid_pronunciations].first,
                               possible_pronunciations: pros[:possible_pronunciations].join(', ') ,
                               pronunciation_source: pros[:source],
                               pronunciation_fetched: true,
                               pronunciation_fetched_times: word.pronunciation_fetched_times + 1
                            })
      word = Word.find_by(pronunciation_fetched: false)
    end
    
    sleep [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 1, 1, 1, 1, 2, 2, 3].sample
    
    if(rand(1..100) < 5)
      sleep(10)
    end
    
  end
  
  def insert_words_from_urls
    loop do
      url = Url.where(is_word_parsed: false).order('processed_order asc').first
      if(! url.nil?)
        insert_words_from_url(url.url)
        url.update_attributes is_word_parsed: true
      end
    end
  end
  
  private
  
  def insert_words_from_url(url)
    content = get_main_content_from_url(url)
    if(WhatLanguage.new(:all).language(content) == :english)
      insert_words_from_text(content)
    end
  end
  
  def get_main_content_from_url(url)
    
    css_selector = ''
    
    if(url.include?('washingtonpost.com'))
      css_selector = 'article[itemprop="articleBody"]'
    elsif(url.include?('bbc.com'))
      css_selector = '.story-body__inner[property="articleBody"]'
    elsif(url.include?('nationalgeographic.com'))
      css_selector = '#article__body span[itemprop="articleBody"]'
    elsif(url.include?('wikihow.com'))
      css_selector = '.section.steps'
    elsif(url.include?('quora.com'))
      css_selector = 'span.rendered_qtext'
    end
    
    return '' if css_selector == ''
    
    doc = Nokogiri::HTML( Url.get_url_content(url) )
    
    text = ''
    
    doc.search(css_selector).each do |elem|
      text += elem.inner_text + '\n\n'
    end
    
    text = ActionController::Base.helpers.strip_tags(text)
    text = ActionController::Base.helpers.strip_links(text)
    
    text
    
  end
  
  def insert_words_from_text(text)
    words = count_words_in_text(text)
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
  
  def count_words_in_text(text)
    count_words = {}
    parse_words_in_text(text).each do |word|
      if(count_words[word].nil?)
        count_words[word] = 1
      else
        count_words[word] += 1
      end
    end
    count_words
  end
  
  def parse_words_in_text(text)
    excluded = ['', '-']
    text.split(/[^A-Za-z\-]+/).map(&:strip).map(&:downcase).select{|w| !excluded.include?(w) }
  end
  
  public 
    
  def correct_pronunciation(pronunciation)
    corrected = pronunciation
    
    #corrected = corrected.gsub('dou', 'dʌz')
    #corrected = corrected.gsub('mouth', 'maʊθ')
    #corrected = corrected.gsub('dzei', 'dʒeɪ')
    #corrected = corrected.gsub('doun', 'daʊn')
    #corrected = corrected.gsub('hous', 'haʊs')
    #corrected = corrected.gsub('floating', 'fləʊtɪŋ')
    #corrected = corrected.gsub('propose', 'prəˈpəʊz')
    #corrected = corrected.gsub('prior', 'ˈpraɪə')
    #corrected = corrected.gsub('found', 'faɪnd')
    #corrected = corrected.gsub('found', 'our')
    #corrected = corrected.gsub('ou', 'əʊ')
    #corrected = corrected.gsub('ai', 'aɪ')
    #corrected = corrected.gsub('oi', 'ɔɪ')
    #corrected = corrected.gsub('ei', 'eɪ')
    #corrected = corrected.gsub('au', 'aʊ')
    #corrected = corrected.gsub('oɪ', 'ɔɪ')
    #corrected = corrected.gsub('(r)', 'ʳ')
    corrected = corrected.gsub('ʌɪ', 'aɪ')
    #corrected = corrected.gsub('oʊ', 'əʊ')
    #corrected = corrected.gsub('ɑr', 'ɑː')
    #corrected = corrected.gsub(/ɜr/, 'ɜː')
    #corrected = corrected.gsub(/o(?!ʊ)/, 'ɒ')
    #corrected = corrected.gsub('ɡ', 'g')
    #corrected = corrected.gsub(/ɜ(?!ː)/, 'ɜː')
    #corrected = corrected.gsub(/i(?!ː)/, 'ɪ')
    #corrected = corrected.gsub(/u(?!ː)/, 'uː')
    #corrected = corrected.gsub('ɛ', 'e')
    
    corrected
  end
  
  def detect_wrong_pronunciations(os= 0, num=1000)
    where(is_pronunciation_corrected: false).offset(os).limit(num).each do |word|
      if(!word.pronunciation.nil? && word.pronunciation != correct_pronunciation(word.pronunciation))
        #word.update_attributes is_pronunciation_corrected: false
        puts "#{word.content}: #{word.pronunciation} -> #{correct_pronunciation(word.pronunciation)}"
      end
    end
  end
  
  def correct_pronunciations
    Word.where(["pronunciation IS NOT ?", nil]).where(is_pronunciation_corrected: false).each do |word|
      word.update_attributes corrected_pronunciation: correct_pronunciation(word.pronunciation), is_pronunciation_corrected: true
    end
  end
  
end
