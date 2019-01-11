namespace :app_proccess do
  
  desc "Crawl urls"
  task crawl_urls: :environment do
    Url.scrawl_urls
  end
  
  desc "Get words from urls and insert into database"
  task get_words_from_urls: :environment do
    Word.insert_words_from_urls
  end
  
  desc "Get words from test/files/english_text and insert into database"
  task get_words_from_file: :environment do
    Word.insert_words_from_file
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
  
  desc "Reset pronunciation_fetched attribute of words"
  task reset_pronunciation_fetched_of_words: :environment do
    Word.where(pronunciation_fetched: true).update_all(pronunciation_fetched: false, pronunciation: nil)
  end
  
  desc "Reset word corrected pronunciations"
  task reset_word_corrected_pronunciations: :environment do
    Word.where(is_pronunciation_corrected: true).update_all(is_pronunciation_corrected: false, corrected_pronunciation: nil)
  end
  
  desc "Reset word pronunciation extracted"
  task reset_word_pronunciation_extracted: :environment do
    Word.where(is_pronunciation_parsed: true).update_all(is_pronunciation_parsed: false)
  end
  
  desc "Reset parsed syllables"
  task reset_parsed_syllables: :environment do
    Syllable.where(is_parsed: true).update_all(is_parsed: false)
  end
  
  desc "Reset processed words"
  task reset_processed_words: :environment do
    Word.where(is_pronunciation_corrected: true).update_all(is_pronunciation_corrected: false, corrected_pronunciation: nil)
    Word.where(is_pronunciation_parsed: true).update_all(is_pronunciation_parsed: false)
    ActiveRecord::Base.connection.execute("TRUNCATE syllables")
  end
  
  desc "Process words"
  task process_words: :environment do
    Word.correct_pronunciations
    Syllable.extract_syllables_from_pronunciations
    Syllable.parse_syllables
  end
  
end
