# encoding=utf-8

class Syllable < ApplicationRecord
  DIPTHONGS_MAP = {
    'aɪ' => 'à',
    'ai' => 'ã',
    'aʊ' => 'ạ',
    'ɑːɪ' => 'ả',
    'ɑː' => 'á',
    'au' => 'ấ',
    'ɔː' => 'ó',
    'ou' => 'ò',
    'ɔi' => 'ỏ',
    'ɔɪ' => 'ô',
    'oi' => 'õ',
    'oʊ' => 'ọ',
    'əʊ' => 'ơ',
    'ɜː' => 'ớ',
    'iː' => 'í',
    'eɪ' => 'ê',
    'ei' => 'ế',
    'eə' => 'ề',
    'ɛə' => 'ể',
    'ɪə' => 'ì',
    'iə' => 'ỉ',
    'jʊ' => 'ũ',
    'juː' => 'ứ',
    'ju' => 'ư',
    'ʊə' => 'ù',
    'uə' => 'ụ',
    'uː' => 'ú',
    '(ə)' => 'ờ',
    'kw' => 'A',
    'tʃ' => 'Á',
    'dʒ' => 'À',
    #'bl' => 'Ả',
    'tr' => 'Ạ',
    'fr' => 'E',
    'tw' => 'É',
    'ɡr' => 'È',
    'kr' => 'Ẻ',
    '(t)' => 'Ẽ',
    #'kl' => 'Ẹ',
    'pr' => 'Ẹ',
    '(d)' => 'đ',
  }
  VOWELS = %w{a ɑ æ e ɛ i ɪ o ɒ ɔ u ʊ ə ɜ ʌ á à ã ạ ả ấ ó ò ỏ õ ọ í ì ỉ ú ù ụ ũ ê ế ề ể ơ ớ ờ ô ư ứ}
  CONSONANTS = %w{b d f g ɡ h j k l m n p r s t v w z ð ŋ ʃ ʒ θ A Á À Ả Ạ E É È Ẻ Ẽ Ẹ đ}
  END_SYLLABLE_CONSONANTS = %w{l m n p ŋ}
end

class << Syllable
  
  def parse_pronunciation(pron)
    {
      consonant_first_syllabels: scan_consonant_first_syllabels(pron),
      vowel_first_syllabels: scan_vowel_first_syllables(pron) 
    }
  end
  
  def scan_consonant_first_syllabels(pron)
    
    #pron = strip_stress_symbols(pron)
    pron = convert_dipthongs(pron)
    
    match1 = not_end_syllable_consonants_regex + '+' + vowels_regex
    match2 = not_end_syllable_consonants_regex + '*' + end_syllable_consonants_regex + vowels_regex
    
    (
      pron.scan( Regexp.new( match1 ) ) +
      pron.scan( Regexp.new( match2 ) )
    )
    .map{|syllable| revert_dipthongs(syllable) }
    .uniq
    
  end
  
  def scan_vowel_first_syllables(pron)
    
    #pron = strip_stress_symbols(pron)
    pron = convert_dipthongs(pron)
    
    match1 = vowels_regex +  end_syllable_consonants_regex
    match2 = vowels_regex + consonants_regex + '+$'
    
    (
      pron.scan( Regexp.new(match1) ) +
      pron.scan( Regexp.new(match2) )
    )
    .map{|syllable| revert_dipthongs(syllable) }
    .uniq
    
  end

  def convert_dipthongs(pron)
    Syllable::DIPTHONGS_MAP.each_pair do |original_dipthong, converted_dipthong|
      pron = pron.gsub(original_dipthong, converted_dipthong)
    end
    pron
  end
  
  def revert_dipthongs(converted_pron)
    reverted = converted_pron
    Syllable::DIPTHONGS_MAP.each_pair do |original_dipthong, converted_dipthong|
      reverted = reverted.gsub(converted_dipthong, original_dipthong)
    end
    reverted
  end
  
  private
  
  def strip_stress_symbols(pron)
    pron.gsub('ˈ', '').gsub('ˌ', '')
  end
  
  def consonants_regex
    '[' + Syllable::CONSONANTS.join('') + ']'
  end
  
  def vowels_regex
    '[' + Syllable::VOWELS.join('') + ']'
  end
  
  def end_syllable_consonants_regex
    '[' + Syllable::END_SYLLABLE_CONSONANTS.join('') + ']'
  end
  
  def not_end_syllable_consonants_regex
    '[' + (Syllable::CONSONANTS - Syllable::END_SYLLABLE_CONSONANTS).join('') + ']'
  end
  
  public

  def extract_syllables(pron, put_match = false)
 
    Syllable::EXCEPTIONS ||= YAML.load(File.read(Rails.root.join('test/files/syllable_extraction_exceptions.yml'))) rescue {}
    
    if( !Syllable::EXCEPTIONS[pron].nil? )
      return Syllable::EXCEPTIONS[pron].split(' ')
    else
      trunks = pron.split(/[ˈˌ]/)
      trunks.map{|trunk| extract_syllable_trunk(trunk, put_match) }.flatten
    end
 
  end
  
  def extract_syllable_trunk(pron, put_match = false)
  
    syllables = []
    left = pron
    
    while left != ''
      result = extract_first_syllable(left, put_match)
      syllables.push( result[:first_syllable] )
      left = result[:left]
    end
    
    syllables
  
  end
  
  def extract_first_syllable(pron, put_match = false)
    
    #pron = strip_stress_symbols(pron)
    pron = convert_dipthongs(pron)
    
    v = vowels_regex
    c = consonants_regex
    ec = end_syllable_consonants_regex
    nec = not_end_syllable_consonants_regex
    
    matches = [
      "^#{c}*#{v}ʳ?#{c}+$",
      #"^#{c}+#{v}ʳ?#{ec}(?=#{nec})",
      "^#{c}+#{v}ʳ?ŋ",
      "^#{c}+#{v}ʳ?#{c}(?=#{c})",
      "^#{c}+#{v}ʳ?",
      "^#{v}ʳ?#{ec}(?=#{c})",
      "^#{v}ʳ?#{c}(?=#{c})",
      "^#{v}ʳ?",
      ".*",
    ]
    
    syllable = nil
    
    matches.each do |match|
      regex = Regexp.new(match)
      syllable = pron.scan(regex).first
      puts "  " + pron + ' =~ ' + match.gsub(v, '[v]').gsub(c, '[c]').gsub(ec, '[ec]') if !syllable.nil? && put_match
      break if !syllable.nil?
    end
    
    {first_syllable: revert_dipthongs(syllable.to_s), left: revert_dipthongs( pron.sub(syllable, '') )}
    
  end
  
end



def run_it(number = 1, only_for = '')
  
  case number
  when 1
    
    tests = YAML.load(File.read(Rails.root.join('test/files/syllable_extraction_tests.yml')))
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

#run_it(1)
run_it(2)

#propose, hous, gai, ðou, our, poust, gud, lai, koin, lai