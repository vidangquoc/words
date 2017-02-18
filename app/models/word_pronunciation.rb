# encoding=utf-8

class WordPronunciation
  
  class << self        
  
    def fetch_for(word)
            
      possible_pronunciations = fetch_from_thefreedictionary(word)
      
      valid_pronunciations = possible_pronunciations.select{|pron| validity(pron) > 0 }.sort{|pron| validity(pron) }
      
      #if valid_pronunciations.length == 0
      #  valid_pronunciations = fetch_from_vdict(word)          
      #end
            
      {
        possible_pronunciations: possible_pronunciations,
        valid_pronunciations: valid_pronunciations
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
      %w{ˈ ˌ ʌ ɑ ː æ e ə ʳ ɪ ɒ ɔ ʊ u b d f g h j k l m n ŋ p r s ʃ t θ ð v w z ʒ ɜ ɡ a o i ɛ}
    end
    
    def validity(pron)
      
      contain_invalid_group = false
      contain_semi_invalid_symbol = false
      
      ['ou', 'oʊ', 'ai', 'oi', 'ei', 'au'].each do |gr|
        if pron.include?(gr)
          contain_invalid_group = true
          break;
        end
      end
      
      ['ɜ', 'ɡ', 'a', 'o', 'i', 'ɛ'].each do |s|
        if pron.include?(s)
          contain_semi_invalid_symbol= true
          break;
        end
      end
      
      if( pron.length >= 2 && (pron.split('') - valid_pronunciation_characters).length == 0 )
        
        if contain_invalid_group
          return 3
        elsif contain_semi_invalid_symbol
          return 2
        else
          return 1
        end
      
      end
      
      -1
    
    end
    
  end
  
end
