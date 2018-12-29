namespace :app_proccess do
  
  desc "Crawl urls"
  task crawl_urls: :environment do
    Url.scrawl_urls
  end
  
  desc "Get words from urls and insert into database"
  task get_words_from_urls: :environment do
    Word.insert_words_from_urls
  end

end
