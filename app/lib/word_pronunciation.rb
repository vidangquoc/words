# encoding=utf-8

class WordPronunciation
  
  class << self        
  
    def fetch_for(word)
      
      source = 'dictionary.cambridge'
      valid_pronunciations = fetch_from_cambridge_dictionary(word)
      possible_pronunciations = valid_pronunciations
      
      #if(!valid_pronunciations.any?)
      #  
      #  source = 'showmeword'
      #  valid_pronunciations = fetch_from_showmeword(word)
      #  possible_pronunciations = valid_pronunciations  
      #  
      #  if( !valid_pronunciations.any? )
      #    source = 'thefreedictionary'
      #    possible_pronunciations = fetch_from_thefreedictionary(word)
      #    valid_pronunciations = possible_pronunciations.select{|pron| validity(pron) > 0 }.sort{|pron| validity(pron) }
      #  end
      
      #end
      
      
      {
        source: source,
        possible_pronunciations: possible_pronunciations,
        valid_pronunciations: valid_pronunciations
      }      
      
    end
    
    
    
    private
    
    def fetch_from_cambridge_dictionary(word)
      
      web_content = ''
      pronunciations = []
      
      file_path = Rails.root.join('test', 'files', 'sample_htmls', "cambridge_dictionary_#{word}.html")
      web_content = File.read(file_path) rescue nil;
 
 
      if web_content.blank?
        #raise("No cached left for #{word}")
        url = "https://dictionary.cambridge.org/dictionary/english/#{CGI.escape(word)}" 
        web_content = open(url, allow_redirections: :safe).read rescue nil
        File.write(file_path, web_content) if !web_content.blank?
      else
        puts('from cache')
      end
      
      if !web_content.blank?
        pronunciations = []
        
        doc = Nokogiri::HTML.parse(web_content)
        
        doc.css(".pos-header").each do |header_node|
          
          header_text = header_node.css('.headword .hw').text.strip
          
          if header_text == word
                   
            header_node.css('span.uk span.pron .ipa').each do |pron_node|
            
              pron_node.css('sup.sp').each do |sup|
                sup_text = sup.text.strip
                new_node = doc.create_element "span"
                new_node.inner_html = sup_text == 'r' ? 'ʳ' : ( sup_text == 'ə' ? '(ə)' : '' ) ;
                sup.replace new_node
              end  
              
              pron = pron_node.text.strip.gsub('/', '').gsub(/\s/, '').gsub('"','') rescue nil

              if !pron.blank?
                if !pronunciations.any?{|item| item == pron }
                  pronunciations.push(pron)
                end
              end
              
            end
            
          end
          
        end
          
      end
      
      pronunciations
      
    end
    
    #def contract_cambridge_html_page(html)
    #  in_doc = Nokogiri::HTML.parse(html)
    #  out_doc = Nokogiri::HTML.parse("<html><body></body></html>");
    #  in_doc.css(".pos-header").each do |header_node|
    #    new_header_node = book = Nokogiri::XML::Node.new('div', out_doc)
    #    new_header_node << header_node.css('.headword')
    #    out_doc.at_css('body') << new_header_node
    #  end
    #  puts out_doc.to_html
    #end
    
    def fetch_from_thefreedictionary(word)
              
      pronunciations = []
      
      url = "http://thefreedictionary.com/#{CGI.escape(word)}" 
      web_content = open(url, allow_redirections: :safe).read rescue nil
         
      if !web_content.nil? 
        pronunciations = Nokogiri::HTML.parse(web_content).css("#Definition .pron").map{|node| node.content.sub('(', '').sub(')', '').sub(' or', '').sub(' often', '').split(/[;,]/).first }
        .compact
        .map(&:strip)
        .uniq
        .map{|pron| pron.gsub(/\s/, '').gsub(/[nv]\./, '') }
      end
      
      pronunciations
      
    end
    
    def fetch_from_macmillandictionary(word)
      
      pronunciations = []
      
      url = "http://www.macmillandictionary.com/pronunciation/british/#{CGI.escape(word)}" 
      web_content = open(url, allow_redirections: :safe).read rescue nil
         
      if !web_content.nil? 
        pronunciations = Nokogiri::HTML.parse(web_content).css(".headbar .ipared").map{|node| node.text.scan(/\/.*\//).first.split('/ /') rescue nil}
        .flatten
        .compact
        .map(&:strip)
        .uniq
        .map{|pron| pron.gsub('/', '').gsub(/\s/, '') }
      end
      
      pronunciations
      
    end
    
    def fetch_from_showmeword(word)
      
      pronunciations = []
      
      url = "http://showmeword.com/definition/english_word/#{CGI.escape(word)}" 
      web_content = open(url, allow_redirections: :safe).read rescue nil
         
      if !web_content.nil? 
        pronunciations = Nokogiri::HTML.parse(web_content).css(".trans_sound .transcription").map{|node| node.text}
        .compact
        .map(&:strip)
        .uniq
        .map{|pron| pron.gsub('|', '').gsub(/\s/, '') }
      end
      
      pronunciations.reverse
      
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
