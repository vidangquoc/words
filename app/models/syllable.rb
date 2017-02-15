# encoding=utf-8

class Syllable < ApplicationRecord
  DIPTHONGS_MAP = {
    'ɑː' => 'á',
    'aɪ' => 'à',
    'ai' => 'ã',
    'aʊ' => 'ạ',
    'au' => 'ả',
    'ɔː' => 'ó',
    'ou' => 'ò',
    'iː' => 'í',
    'ɪə' => 'ì',
    'ʊə' => 'ù',
    'juː' => 'ụ',
    'jʊ' => 'ũ',
    'uː' => 'ú',
    'eɪ' => 'ê',
    'ei' => 'ế',
    'eə' => 'ề',
    'əʊ' => 'ơ',
    'ɜː' => 'ớ',
    'kw' => 'ố',
    'tʃ' => 'ồ',
    'dʒ' => 'ổ',
  }
  VOWELS = %w{a ɑ æ e i ɪ o ɒ ɔ u ʊ ə ɜ ʌ á à ã ạ ả ó ò í ì ú ù ụ ũ ê ế ề ơ ớ}
  CONSONANTS = %w{b d f g h j k l m n p r s t v w z ð ŋ ʃ ʒ θ ố ồ ổ}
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
    
    pron = strip_stress_symbols(pron)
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
    
    pron = strip_stress_symbols(pron)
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

  def find_pronunciations(number_of_syllables, number_of_pronunciations = 50)
    found = 0
    prons = []
    Word.find_each do |word|
      if(Syllable.scan_consonant_first_syllabels(word.pronunciation.to_s).length == number_of_syllables)
        prons.push(word.pronunciation)
        found += 1
      end
      if found >= number_of_pronunciations
        break;
      end
    end
    prons.sort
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
  
  def extract_syllables(pron)
  
    syllables = []
    left = pron
    
    while left != ''
      result = extract_first_syllable(left)
      syllables.push( result[:first_syllable] )
      left = result[:left]
    end
    
    syllables
  
  end
  
  def extract_first_syllable(pron)
    
    pron = strip_stress_symbols(pron)
    pron = convert_dipthongs(pron)
    
    matches = [
      '^' + consonants_regex + '*' + vowels_regex + consonants_regex +  '+' + '$',
      '^' + consonants_regex + '+' + vowels_regex + end_syllable_consonants_regex + '(?=' + consonants_regex + ')',
      '^' + consonants_regex + '+' + vowels_regex + consonants_regex + '(?=' + consonants_regex + ')' ,
      '^' + consonants_regex + '+' + vowels_regex,
      '^' + vowels_regex + end_syllable_consonants_regex + '(?=' + consonants_regex + ')',
      '^' + vowels_regex + consonants_regex + '(?=' + consonants_regex + ')',
      '^' + vowels_regex,
      '.*'
    ]
    
    syllable = nil
    
    matches.each do |match|
      regex = Regexp.new(match)
      syllable = pron.scan(regex).first
      
      #if !syllable.nil?
      #  puts pron + ' matches ' + match
      #end
      break if !syllable.nil?
    end
    
    {first_syllable: revert_dipthongs(syllable.to_s), left: revert_dipthongs( pron.sub(syllable, '') )}
    
  end
  
end

tests = {
  "ˌriːɪnˈfɔːst" => "riː ɪn fɔːst",
  "əʊnlɪ" => "əʊn lɪ",
  "ˈɔːlsəʊ" => "ɔːl səʊ",
  "ˈɑːnsə" => "ɑːn sə",
  "ˈɑːtɪst" => "ɑː tɪst",
  "rɪˈfjuːt" => "rɪ fjuːt",
  "wɪˈðaʊt" => "wɪ ðaʊt",
  "əˈveɪləbəl" => "ə veɪ lə bəl",
  "ˈdjʊərɪŋ" => "djʊə rɪŋ",
  "məʊmənt" => "məʊ mənt",
  "ˈmɪnɪt" => "mɪ nɪt",
  "ˈmʊərɪŋz" => "mʊə rɪŋz",
  'ˈɪnəsənt' => 'ɪ nə sənt',
  'dɪˌskrɪmɪˈneɪʃən' => 'dɪ skrɪ mɪ neɪ ʃən',
  'ˌkɒntrəˈdɪktərɪ' => 'kɒn trə dɪk tə rɪ',
  'ədvɑːntɪdʒ' => 'əd vɑːn tɪdʒ',
  'ˈnætʃrəlɪ' => 'nætʃ rə lɪ',
  "ˈprɒbəblɪ" => "prɒ bə blɪ",
  "ˈpɜːtʃɪsɪŋ" => "pɜː tʃɪ sɪŋ",
  "ˈspɪrɪtjʊəl" => "spɪ rɪ tjʊ əl",
  "ˈtiːnˌeɪdʒə" => "tiːn eɪ dʒə", #?
  "ˌsɪtjʊˈeɪʃən" => "sɪ tjʊ eɪ ʃən",
  "ˌsɪŋəˈpɔː" => "sɪŋ ə pɔː", #?
  "ðei" => "ðei",
  "meik" => "meik",
  "aut" => "aut",
  "bai" => "bai",
  "məˈtɪərɪəlz" => "mə tɪə rɪəlz",
  "ɔv" => "ɔv",
  "sʌm" => "sʌm",
  "ˌdɪsədˈvɑːntɪdʒ" => "dɪs əd vɑːn tɪdʒ",
  "rɪˈkwaɪə" => "rɪ kwaɪ ə",
  "ðeə" => "ðeə",
  "bouθ" => "bouθ",
  
}

tests.each_pair do |input, expected|
  result = Syllable.extract_syllables(input).join(' ')
  if result != expected
    puts result + " | (#{input})"
  end
end

#one = Syllable.find_pronunciations(1, 100)
#two = Syllable.find_pronunciations(2, 100)
#three = Syllable.find_pronunciations(3, 100)
#four = Syllable.find_pronunciations(4, 100)
#five = Syllable.find_pronunciations(5, 100)


#Word.offset(2*50).limit(50).each do |word|
#  puts Syllable.extract_syllables(word.pronunciation).join(' ') + " (#{word.pronunciation})" if !word.pronunciation.nil?
#end
