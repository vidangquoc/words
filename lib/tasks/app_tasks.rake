namespace :app_tasks do
  
  desc "Do every thing from scrawling urls to parsing syllables" 
  task work: :environment do
    Url.scrawl_urls
    Word.insert_words_from_urls
    Word.fetch_pronunciation_for_words
    Word.correct_pronunciations
    Syllable.extract_syllables_from_pronunciations
    Syllable.parse_syllables
  end
  
  desc "Test syllable extraction with a small set of test syllables"
  task syllable_extraction_tests: :environment do
    tests = YAML.load(File.read( 'test/files/syllable_extraction_tests.yml' ))
    test_syllable_extraction tests
  end
  
  desc "Test syllable extraction with the full set of test syllables"
  task syllable_extraction_full_tests: :environment do
    tests = YAML.load(File.read( 'test/files/syllable_extraction_full_tests.yml' ))
    test_syllable_extraction tests
  end
  
  def test_syllable_extraction(tests, only_for = '')
    
    errors = 0
    
    tests.each_pair do |input, expected|
      
      if(only_for != '')
        if input == only_for
          result = Syllable.extract_syllables(input, true)
          puts result.join(' ')
        end
      else
        result = Syllable.extract_syllables(input).join(' ')
        if result != expected
          puts result + " | (#{input})"
          errors += 1;
        end
      end
      
    end
    
  end
  
end
