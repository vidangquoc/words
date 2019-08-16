class SoundFinder
end

class << SoundFinder
  
  def find_sound_and_save(word, source = :macmillan)
    
    if source == :macmillan
      sound = fetch_sound_from_macmillandictionary(word)
    elsif source == :cambridge
      sound = fetch_sound_from_cambridge_dictionary(word)
    elsif source == :google
      sound = fetch_sound_from_google(word)
    else
      sound = fetch_sound_from_google_tts(word)
    end
    
    if(!sound.nil?)
      
      sound = sound[0] if sound.instance_of? Array
      
      write_binary( Rails.root.join("public/pron/sounds/#{word}.mp3"), sound )
      
    end
    
  end
  
  private
  
  
  def fetch_sound_from_macmillandictionary(word)
    
    sound_url = fetch_sound_source_from_macmillandictionary(word)
    
    if !sound_url.nil?
      return get_url_content( sound_url )
    end
    
    nil    
    
  end
  
  def fetch_sound_source_from_macmillandictionary(word)
    url = "http://www.macmillandictionary.com/pronunciation/british/#{CGI.escape(word)}" 
    web_content = open(url, allow_redirections: :safe).read rescue nil
    Nokogiri::HTML.parse(web_content).at("img.audio_play_button").attr('data-src-mp3') rescue nil
  end
  
  def fetch_sound_from_cambridge_dictionary(word)
    
    sound_url = fetch_sound_source_from_cambridge_dictionary(word)
    
    if !sound_url.nil?
      return get_url_content( sound_url )
    end
    
    nil    
    
  end
  
  def fetch_sound_source_from_cambridge_dictionary(word)
    url = "https://dictionary.cambridge.org/dictionary/english/#{CGI.escape(word)}"
    pronunciation = Word.find_by(content: word)
    web_content = open(url, allow_redirections: :safe).read rescue nil
    doc = Nokogiri::HTML.parse(web_content)
    audio_node = doc.css('span.uk')
    audio_node = audio_node.detect do |node|
      puts "->" + node.at('span.ipa').text().strip + "<-"
      puts pronunciation.pronunciation
      node.at('span.ipa').text() == pronunciation.pronunciation
    end
    #.detect{|node| node.at('span.ipa').text() == pronunciation.pronunciation }
    #puts audio_node.text();
    #selector = "span.uk:has(span.pron>span.ipa)" #[text()=\"" + pronunciation.pronunciation + "\"]
    #Nokogiri::HTML.parse(web_content).at(selector).at("span.audio_play_button").attr('data-src-mp3');
  end
  
  def fetch_sound_from_google_tts(word)
    
    sound_url = fetch_sound_source_from_google_tts(word)
    
    if !sound_url.nil?
      return get_url_content( sound_url )
    end
    
    nil    
      
  end
  
  def fetch_sound_source_from_google_tts(word)
    output = `gulp google_tts -t="#{word}"`
    output.split("\n").select{|line| line =~ /^http/}.last
  end
  
  def fetch_sound_from_google(word)
            
    word_sound_url = 'http://ssl.gstatic.com/dictionary/static/sounds/de/0/{word}.mp3'
    word_sound_url1 = 'http://ssl.gstatic.com/dictionary/static/sounds/de/0/{word}@1.mp3'
    word_sound_url2 = 'http://ssl.gstatic.com/dictionary/static/sounds/de/0/{word}@2.mp3'
          
    content = get_url_content( word_sound_url.sub("{word}", word) )

    if content

      return content

    else

      content1 = get_url_content( word_sound_url1.sub("{word}", word) )
      content2 = get_url_content( word_sound_url2.sub("{word}", word) )
      
      if (content1 && content2)
          
        return  [content1, content2]
      
      end

    end
    
    return nil
               
  end
  
  def get_url_content(url)
    open(url).read || nil
  rescue         
  end
  
  def write_binary(file_path, data)
    create_dir_if_not_exist(file_path)
    File.open(file_path, 'wb') {|file| file.write(data) }
  end
  
  def create_dir_if_not_exist(file_path)
    dirname = File.dirname(file_path)
    unless File.directory?(dirname)
      FileUtils.mkdir_p(dirname)
    end
  end
    
end