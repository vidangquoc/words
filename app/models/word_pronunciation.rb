# encoding=utf-8

class WordPronunciation
  
  class << self        
  
    def fetch_for(word)
            
      possible_pronunciations = fetch_from_thefreedictionary(word)
      
      valid_pronunciations = possible_pronunciations.select{|pron| is_valid_pronunciation(pron) }
      
      #if valid_pronunciations.length == 0
      #  valid_pronunciations = fetch_from_vdict(word)          
      #end
            
      {
        possible_pronunciations: possible_pronunciations,
        valid_pronunciation: valid_pronunciations.first
      }      
      
    end
    
    private
    
    def fetch_from_thefreedictionary(word)
              
      pronunciations = []
      
      url = "http://thefreedictionary.com/#{CGI.escape(word)}" 
      web_content = open(url, allow_redirections: :safe).read rescue nil
         
      if !web_content.nil? 
        pronunciations = Nokogiri::HTML.parse(web_content).css("#Definition .pron").map{|node| node.content.sub('(', '').sub(')', '').split(';').first }
        .uniq
        .map(&:strip)
        .map{|pron| pron.gsub(/\s/, '')}
      end
      
      pronunciations
      
    end
    
    def fetch_from_vdict(word)
      
      url = "https://vdict.com/word?word=#{CGI.escape(word)}"
      web_content = open(url, allow_redirections: :safe).read rescue ''
      
      pronunciations = Nokogiri::HTML.parse(web_content).css(".pronounce").map { |node| node.content.split(/[,\s\/]+/)}
      .flatten
      .uniq
      .map(&:strip)
      .map{|pron| pron.gsub(/\s/, '')}
      .select{|pron| is_valid_pronunciation(pron) }
      
      pronunciations
      
    end
    
    def valid_pronunciation_characters
      %w{ˈ ˌ ʌ ɑ ː æ e ɛ ə ɜ ʳ ɪ i ɒ ɔ ʊ u a o b d f g h j k l m n ŋ p r s ʃ t θ ð v w z ʒ}
    end
    
    def is_valid_pronunciation(pron)
      pron.length >= 2 && (pron.split('') - valid_pronunciation_characters).length == 0
    end
    
  end
  
end
