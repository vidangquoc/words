class Url < ApplicationRecord
  ALLOWED_DOMAINS = ['washingtonpost.com', 'bbc.com', 'nationalgeographic.com', 'wikihow.com', 'quora.com']
end

class << Url
  
  def scrawl_urls()
    loop do
      scraw_next_url()
    end
  end
  
  def get_url_content(url)
    open(url, allow_redirections: :safe).read rescue ''
  end
  
  private
  
  def scraw_next_url()
    
    url = nil
    min_count = 0
    
    Url::ALLOWED_DOMAINS.each do |domain|
      
      query = Url.where(is_url_scrawled: false).where(['url like ?', "%#{domain}%"])
      
      count = query.count
      
      min_count = count if min_count == 0
      
      if count > 0 && count <= min_count
        min_count = count
        url = query.order('processed_order asc').first
      end
      
    end  
    
    if(! url.nil?)
      get_and_save_urls_from_url(url.url)
      url.update_attributes is_url_scrawled: true
    end
    
  end
  
  
  def get_and_save_urls_from_url(url)
    
    parse_urls_from_url(url).each do |url|
      
      if( ! Url.find_by(url: url) )
        Url.create!(url: url, processed_order: rand(1..10)) rescue nil
      end
      
    end
    
  end
  
  def parse_urls_from_url(url)
    content = self.get_url_content(url)
    if(WhatLanguage.new(:all).language(content) == :english)
      parse_urls_from_text( content )
    end
  end
  
  def parse_urls_from_text(text)
    
    if ! text.valid_encoding?
      return []
      #text = text.encode("UTF-16be", :invalid=>:replace, :replace=>"?").encode('UTF-8')
    end
    
    
    text.scan(URI.regexp).map do |url_parts|
      
      protocal = url_parts.shift
      url = nil
      
      if(protocal =~ /^http/)
        
        url = protocal + "://" + url_parts.join('')
        
        if( !valid_url?( url) )
          url = nil
        end
      
      end
      
      url
      
    end.compact
  
  end
  
  
  def valid_url?(url)
    
    domain_valid = false
    valid = false
    
    included_extensions = ['.html', '.htm', '']
    
    Url::ALLOWED_DOMAINS.each do |domain|
      if(url.include?(domain))
        domain_valid = true
      end
    end  
    
    if( domain_valid && included_extensions.include?( File.extname(url) ) )
      valid = true
    end
    
    valid
  
  end

end

#text = Url.get_content('https://www.washingtonpost.com/')
#Url.parse_urls(text).each{|url| puts url}
#['https://www.washingtonpost.com/',
# 'https://www.washingtonpost.org/',
# 'https://img.washingtonpost.com/rf/image_1248x701/2010-2019/WashingtonPost/2017/02/13/National-Politics/Images/Trump_Veterans_Affairs_25679.jpg-ca254.jpg',
# 'https://'
# ].each do |url|
#  puts url
#  puts Url.valid_url?(url).to_s
#end
