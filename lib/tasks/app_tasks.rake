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
  task test_syllable_extraction: :environment do
    tests = YAML.load(File.read( 'test/files/syllable_extraction_tests.yml' ))
    test_syllable_extraction tests
  end
  
  desc "Test syllable extraction with the full set of test syllables"
  task test_syllable_extraction_full: :environment do
    tests = YAML.load(File.read( 'test/files/syllable_extraction_full_tests.yml' ))
    test_syllable_extraction tests
  end
  
  desc "Dump syllable extration results to a file"
  task dump_syllable_extraction: :environment do
    tests = {}
    Word.order('frequency desc').offset(0*100).limit(100).each do |word|
      tests[word.corrected_pronunciation] = Syllable.extract_syllables(word.corrected_pronunciation).join(' ') if !word.corrected_pronunciation.nil?
    end
    File.write( Rails.root.join('test/files/syllable_extraction_dump.yml'), YAML.dump(tests) )
  end
  
  desc "Collect syllable extraction exceptions from tests and dump to a file"
  task collect_syllable_extraction_exceptions: :environment do
    tests = YAML.load(File.read(Rails.root.join('test/files/syllable_extraction_tests.yml')))
    exceptions = {}
    
    tests.each_pair do |input, expected|
      result = Syllable.extract_syllables(input).join(' ')
      if result != expected
        exceptions[input] = expected
      end
    end
    
    current_exceptions = YAML.load(File.read(Rails.root.join('test/files/syllable_extraction_exceptions.yml'))) rescue {}
    
    exceptions = current_exceptions.merge( exceptions )
    
    File.write( Rails.root.join('test/files/syllable_extraction_exceptions.yml'), YAML.dump(exceptions) )
    
    nil
  
  end
  
  desc "Collect syllable extraction exceptions from tests and dump to a file"
  task sandbox: :environment do
    Sandbox::play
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
    
    puts "FAIL TESTS: #{errors}" if only_for == ''
    
    nil
    
  end
  
end
