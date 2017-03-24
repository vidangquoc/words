class SoundFinder
end

class << SoundFinder
  
  def find_sound_and_save(word)
    
    sounds = word_to_speech(word)
    
    if(!sounds.nil?)
      
      if sounds.instance_of? Array
        write_binary( Rails.root.join("public/pron/sounds/#{word}_1.mp3"), sounds[0] )
        write_binary( Rails.root.join("public/pron/sounds/#{word}_2.mp3"), sounds[1] )
      else
        write_binary( Rails.root.join("public/pron/sounds/#{word}.mp3"), sounds )
      end
      
      return true
    else
      return false
    end
    
  end
  
  private
  
  def word_to_speech(word)
            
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