


def run_it(number = 1, only_for = '')
  
  case number
  when 1, 11
    
    file = Rails.root.join('test/files/syllable_extraction_tests.yml') if number == 1
    file = Rails.root.join('test/files/syllable_extraction_full_tests.yml') if number == 11
    
    tests = YAML.load(File.read( file ))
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
    
    puts "ERRORS: #{errors}" if only_for == ''
    
    nil
  
  when 2
    
    tests = {}
    Word.order('frequency desc').offset(114*100).limit(100).each do |word|
      tests[word.corrected_pronunciation] = Syllable.extract_syllables(word.corrected_pronunciation).join(' ') if !word.corrected_pronunciation.nil?
    end
    
    File.write( Rails.root.join('test/files/syllable_extraction_dump.yml'), YAML.dump(tests) )
  
  when 3
    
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

end

run_it(1, 'ˈjʊərəp')
#run_it(2)
#puts Syllable.find_syllables('single_consonant', 't').inspect;
#Syllable.create_lists