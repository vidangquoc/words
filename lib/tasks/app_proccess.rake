namespace :app_proccess do
  
  desc "Crawl urls"
  task crawl_urls: :environment do
    Url.scrawl_urls
  end
  
  desc "Get words from urls and insert into database"
  task get_words_from_urls: :environment do
    Word.insert_words_from_urls
  end
  
  desc "Get pronunciations for words and insert into database"
  task fetch_pronunciations_for_words: :environment do
    Word.fetch_pronunciation_for_words
  end
  
  desc "Correct pronunciations"
  task correct_pronunciations: :environment do
    Word.correct_pronunciations
  end
  
  desc "Extract syllables from pronunciations"
  task extract_syllables_from_pronunciations: :environment do
    Syllable.extract_syllables_from_pronunciations
  end
  
  desc "Parse syllables to smaller parts"
  task parse_syllables: :environment do
    Syllable.parse_syllables
  end
  
  desc "Reset word pronunciations"
  task reset_word_pronunciations: :environment do
    Word.where(pronunciation_fetched: true).update_all(pronunciation_fetched: false, pronunciation: nil)
  end
  
  desc "Reset word corrected pronunciations"
  task reset_word_corrected_pronunciations: :environment do
    Word.where(is_pronunciation_corrected: true).update_all(is_pronunciation_corrected: false, corrected_pronunciation: nil)
  end
  
end
