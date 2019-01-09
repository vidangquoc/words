# encoding=utf-8

class Syllable < ApplicationRecord
  
  belongs_to :word
  
  NUMBER_OF_EXAMPLES = 10
  
  GROUPS_MAP = {
    'aɪ' => 'à',
    'ai' => 'ã',
    'aʊ' => 'ạ',
    'ɑːɪ' => 'ả',
    'ɑː' => 'á',
    'au' => 'ấ',
    'ʌɪ' => 'ầ',
    'ɔː' => 'ó',
    'ou' => 'ò',
    'ɔi' => 'ỏ',
    'ɔɪ' => 'ô',
    'oi' => 'õ',
    'oʊ' => 'ọ',
    'əʊ' => 'ơ',
    'ɜː' => 'ớ',
    '(ə)' => 'ờ',
    'əː' => 'ở',
    'iː' => 'í',
    'eɪ' => 'ê',
    'ei' => 'ế',
    'eə' => 'ề',
    'ɛə' => 'ể',
    'ɛː' => 'ệ',
    'ɪə' => 'ì',
    'iə' => 'ỉ',
    'jʊ' => 'ũ',
    'juː' => 'ứ',
    'ju' => 'ư',
    'ʊə' => 'ù',
    'uə' => 'ụ',
    'uː' => 'ú',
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
  
  VOWELS = %w{á à ã ạ ả ấ ầ ó ò ỏ õ ọ í ì ỉ ú ù ụ ũ ê ế ề ể ệ ơ ớ ờ ở ô ư ứ a ɑ æ e ɛ i ɪ o ɒ ɔ u ʊ ə ɜ ʌ ʳ ː ( )}
  CONSONANTS = %w{A Á À Ả Ạ E É È Ẻ Ẽ Ẹ đ b d f g ɡ h j k l m n p r s t v w z ð ŋ ʃ ʒ θ}
  END_SYLLABLE_CONSONANTS = %w{l m n p ŋ}
  VALID_CONSONANTS = %w{d t v f b p g k θ ð s z ʃ ʒ tʃ dʒ h r j m n ŋ l w}
  VALID_VOWELS = %w{iː e æ ɪ ə ʌ ʊ ɜː ɑː uː ɔː ɒ ɪə eɪ ʊə ɔɪ əʊ eə aɪ aʊ}
  
  def parse_syllables
    
    consonant_syllable = Syllable.scan_consonant_first_syllable(self.syllable)
    corrected_consonant_syllable = Syllable.standadize_syllable(consonant_syllable)
    single_consonant_syllable = Syllable.scan_consonant_vowel_syllable(self.syllable)
    corrected_single_consonant_syllable = Syllable.standadize_syllable(single_consonant_syllable)
    single_consonant_last_syllable = Syllable.scan_vowel_consonant_last_syllable(self.syllable)
    corrected_single_consonant_last_syllable = Syllable.standadize_syllable(single_consonant_last_syllable)
    vowel_syllable = Syllable.scan_vowel_first_syllable(self.syllable)
    corrected_vowel_syllable = Syllable.standadize_syllable(vowel_syllable)
    single_vowel_syllable = Syllable.scan_vowel_consonant_syllable(self.syllable)
    corrected_single_vowel_syllable = Syllable.standadize_syllable(single_vowel_syllable)
    consonant_vowel_consonant_syllable = Syllable.scan_consonant_vowel_consonant_syllable(syllable)
    corrected_consonant_vowel_consonant_syllable = Syllable.standadize_syllable(consonant_vowel_consonant_syllable)
      
    attributes = {
      consonant:  consonant_syllable,
      corrected_consonant:  corrected_consonant_syllable,
      single_consonant: single_consonant_syllable,
      corrected_single_consonant: corrected_single_consonant_syllable,
      vowel: vowel_syllable,
      corrected_vowel: corrected_vowel_syllable,
      single_vowel: single_vowel_syllable,
      corrected_single_vowel: corrected_single_vowel_syllable,
      leading_consonants: Syllable.scan_leading_consonants(self.syllable),
      ending_consonants: Syllable.scan_ending_consonants(self.syllable),
      consonant_vowel_consonant: consonant_vowel_consonant_syllable,
      corrected_consonant_vowel_consonant: Syllable.standadize_syllable(corrected_consonant_vowel_consonant_syllable),
      single_consonant_last: single_consonant_last_syllable,
      corrected_single_consonant_last: corrected_single_consonant_last_syllable,
      is_parsed: true
    }
    
    update_attributes attributes
  
  end
  
end

class << Syllable
  
  def parse_syllables(force = false)
  
    query = all
    query = where(is_parsed: false) if !force
  
    query.each do |syllable|
      syllable.parse_syllables
    end
  
  end
  
  def extract_syllables_from_pronunciations(max_id = 10000000000)
    
    syllable_records = []
    parsed_word_ids = []
    deleted_syllable_ids = []
    
    Word.where(is_pronunciation_parsed: false).where(["pronunciation IS NOT NULL AND corrected_pronunciation IS NOT NULL"]).where(["id <= ?", max_id]).each do |word|
      
      #deleted_syllable_ids += (Syllable.where(word_id: word.id).map(&:id))
      syllables = extract_syllables(word.corrected_pronunciation)
      
      syllables.each do |syllable|
        syllable_records << Syllable.new(syllable: syllable, word_id: word.id)
      end
      
      #word.update_attributes is_pronunciation_parsed: true
      parsed_word_ids << word.id
      
      if syllable_records.count > 1000
        Syllable.import syllable_records
        Word.where(id: parsed_word_ids).update_all is_pronunciation_parsed: true
        syllable_records = []
        parsed_word_ids = []
      end

    end
    
    Syllable.import syllable_records
    Word.where(id: parsed_word_ids).update_all is_pronunciation_parsed: true
    #Syllable.where(id: deleted_syllable_ids).delete_all
  
  end
  
  def extract_syllables(pron, put_match = false)
 
    Syllable::EXCEPTIONS ||= YAML.load(File.read(Rails.root.join('test/files/syllable_extraction_exceptions.yml'))) rescue {}
    
    #if( !Syllable::EXCEPTIONS[pron].nil? )
    #  return Syllable::EXCEPTIONS[pron].split(' ')
    #else
      trunks = pron.split(/[ˈˌ\.]/).select{|trunk| trunk != ''}
      trunks.map{|trunk| extract_syllable_trunk(trunk, put_match) }.flatten
    #end
 
  end
  
  def scan_consonant_first_syllable(syllable)
    syllable.scan(regex "^#{c}+#{v}+$").first
  end
  
  def scan_vowel_first_syllable(syllable)
    syl = convert_groups(syllable).scan(regex "^#{v}#{c}+$").first
    syl.nil? ? nil : revert_groups(syl)
  end
  
  def scan_vowel_consonant_syllable(syllable)
    syl = convert_consonant_groups(syllable).scan(regex "^#{v}+#{c}$").first
    syl.nil? ? nil : revert_consonant_groups(syl)
  end
  
  def scan_consonant_vowel_syllable(syllable)
    syl = convert_consonant_groups(syllable).scan(regex "^#{c}#{v}+$").first
    syl.nil? ? nil : revert_consonant_groups(syl)
  end
  
  def scan_vowel_consonant_last_syllable(syllable)
    syl = convert_consonant_groups(syllable).scan(regex "#{v}+#{c}").first
    syl.nil? ? nil : revert_consonant_groups(syl)
  end
  
  def scan_consonant_vowel_consonant_syllable(syllable)
    syl = convert_consonant_groups(syllable).scan(regex "#{c}#{v}+#{c}").first
    syl.nil? ? nil : revert_consonant_groups(syl)
  end
  
  def scan_leading_consonants(syllable)
    syllable.scan(regex "^#{c}#{c}+").first
  end
  
  def scan_ending_consonants(syllable)
    syllable.scan(regex "#{c}#{c}+$").first
  end
  
  def find_syllables(type, start_symbol, match_first = true)
    
    match = match_first ? "#{start_symbol}%" : "%#{start_symbol}"
    
    sql = "SELECT #{type}, sum(words.frequency) AS count FROM syllables INNER JOIN words ON syllables.word_id = words.id WHERE #{type} like '#{match}' GROUP BY #{type} ORDER BY count desc"
    
    select_valid_sylables(Hash[ActiveRecord::Base.connection.execute(sql).to_a])
    
  end
  
  def create_lists(for_development = true)
    generate_layout(for_development)
    create_vowel_first_lists
    create_consonant_first_lists
    dump_leading_consonants_list
    dump_ending_consonants_list
    create_leading_consonants_list
    create_ending_consonants_list
    move_index
  end
  
  def create_leading_consonants_list(return_list = false)
    file_path = Rails.root.join('public/pron/assets/leading_consonants.cons')
    consonant_groups = File.read( file_path ).split("\n").map(&:strip)
    consonant_groups = Hash[consonant_groups.map{|consonant_group| [consonant_group, 0]}]
    if return_list
      return consonant_groups 
    else
      create_syllable_html_list(consonant_groups, 'consonant_groups', 'leading_consonant_groups', 'leading_consonants')
    end  
  end
  
  def create_ending_consonants_list(return_list = false)
    file_path = Rails.root.join('public/pron/assets/ending_consonants.cons')
    consonant_groups = File.read( file_path ).split("\n").map(&:strip)
    consonant_groups = Hash[consonant_groups.map{|consonant_group| [consonant_group, 0]}]
    if return_list
      return consonant_groups 
    else
      create_syllable_html_list(consonant_groups, 'consonant_groups','ending_consonant_groups', 'ending_consonants')
    end
  end
  
  def create_vowel_first_list(vowel, return_list = false)
    
    syllables = find_syllables('corrected_single_vowel', vowel)
      
    valid_syllables = syllables[:valid].select { |syl, count| syl !~ /r$/ and extract_vowel(syl) == vowel }
    
    if return_list
      return valid_syllables
    else
    
      create_syllable_html_list(valid_syllables, 'vowel_first', vowel, 'corrected_single_vowel', vowel)
      
      invalid_syllables = syllables[:invalid]
      create_syllable_html_list(invalid_syllables, 'vowel_first/strange', vowel, 'corrected_single_vowel', vowel) if invalid_syllables.any?

    end
  
  end

  def create_triple_syllable_list(consonant, return_list = false)
    syllables = find_syllables('corrected_consonant_vowel_consonant', consonant)
      
    valid_syllables = syllables[:valid].select { |syl, count| !( (consonant == 't' && /^tʃ/ =~ syl) || (consonant == 'd' && /^dʒ/ =~ syl) ) }
    
    if return_list
      return valid_syllables
    else
    
      create_syllable_html_list(valid_syllables, 'consonant_vowel_consonant', consonant, 'corrected_consonant_vowel_consonant', consonant)
      
      invalid_syllables = syllables[:invalid]
      create_syllable_html_list(invalid_syllables, 'triple_syllable/strange', consonant, 'corrected_single_vowel', consonant) if invalid_syllables.any?

    end
    
  end
  
  def create_consonant_first_list(consonant, return_list = false)
 
    syllables = find_syllables('corrected_single_consonant', consonant)
      
    valid_syllables = syllables[:valid].select { |syl, count| ! (  (consonant == 'd' && syl.include?('ʒ') ) || (consonant == 't' && syl.include?('ʃ') ) || syl=='d'  )}
    
    if return_list
      return valid_syllables
    else
  
      create_syllable_html_list(valid_syllables, 'consonant_first', consonant, 'corrected_single_consonant', consonant) if valid_syllables.any?
      
      invalid_syllables = syllables[:invalid].select { |syl, count| !(  (consonant == 'd' && syl.include?('ʒ') ) || (consonant == 't' && syl.include?('ʃ') )  )}
      create_syllable_html_list(invalid_syllables, 'consonant_first/strange', consonant, 'corrected_single_consonant', consonant) if invalid_syllables.any?
  
    end
  
  end

  def create_consonant_last_list(consonant, return_list = false)
    
    syllables = find_syllables('corrected_single_consonant_last', consonant, false)

    valid_syllables = syllables[:valid].select { |syl, count| ! (  (consonant == 'd' && syl.include?('ʒ') ) || (consonant == 't' && syl.include?('ʃ') ) || syl=='d'  )}
    
    if return_list
      return valid_syllables
    else
  
      create_syllable_html_list(valid_syllables, 'consonant_first', consonant, 'corrected_single_consonant', consonant) if valid_syllables.any?
      
      invalid_syllables = syllables[:invalid].select { |syl, count| !(  (consonant == 'd' && syl.include?('ʒ') ) || (consonant == 't' && syl.include?('ʃ') )  )}
      create_syllable_html_list(invalid_syllables, 'consonant_first/strange', consonant, 'corrected_single_consonant', consonant) if invalid_syllables.any?
  
    end
  
  end
  
  def correct_syllable(syllable)
    
    return nil if syllable.nil?
    
    corrected = syllable
    
    corrected = corrected.gsub('iə', 'ɪə')
    corrected = corrected.gsub('ɛə', 'eə')
    corrected = corrected.gsub('uə', 'ʊə')
    corrected = corrected.gsub('ou', 'əʊ')
    corrected = corrected.gsub('ai', 'aɪ')
    corrected = corrected.gsub('ɑɪ', 'aɪ')
    corrected = corrected.gsub('oi', 'ɔɪ')
    corrected = corrected.gsub('ei', 'eɪ')
    corrected = corrected.gsub('au', 'aʊ')
    corrected = corrected.gsub('oɪ', 'ɔɪ')
    corrected = corrected.gsub('ʳ', '')
    corrected = corrected.gsub('ʌɪ', 'aɪ')
    corrected = corrected.gsub('oʊ', 'əʊ')
    corrected = corrected.gsub('ɛ', 'e')
    corrected = corrected.gsub('ɡ', 'g')
    corrected = corrected.gsub(/o(?!ʊ)/, 'ɒ')
    corrected = corrected.gsub('əː', 'ɜː')
    
    #corrected = corrected.gsub('ɑr', 'ɑː')
    #corrected = corrected.gsub(/ɜr/, 'ɜː')
    #corrected = corrected.gsub(/ɜ(?!ː)/, 'ɜː')
    #corrected = corrected.gsub(/i(?!ː)/, 'ɪ')
    #corrected = corrected.gsub(/u(?!ː)/, 'uː')
    
    
    corrected
    
  end
  
  def standadize_syllable(syllable)
    
    return nil if syllable.nil?
    
    syllable
    .gsub('ʳ', '')
    .gsub('(ə)', 'ə')
    
  end
  
  def select_words(field, field_value, offset = 0, limit = Syllable::NUMBER_OF_EXAMPLES)
    
    sql = "
      SELECT DISTINCT words.* FROM words
      INNER JOIN syllables
        ON words.id = syllables.word_id
      LEFT JOIN excluded_syllables
        ON words.content = excluded_syllables.word
        AND excluded_syllables.syllable_type = '#{field}'
        AND excluded_syllables.syllable = '#{field_value}'
      WHERE syllables.#{field} = '#{field_value}' AND excluded_syllables.id IS NULL
      ORDER BY words.frequency DESC, words.id ASC
      LIMIT #{offset}, #{limit}
    ";
        
    Syllable.find_by_sql(sql).to_a
    
  end
  
  def create_dir_if_not_exist(file_path)
    dirname = File.dirname(file_path)
    unless File.directory?(dirname)
      FileUtils.mkdir_p(dirname)
    end
  end
  
  private
  
  def dump_leading_consonants_list
    
    sql = "SELECT leading_consonants, sum(words.frequency) AS count FROM syllables INNER JOIN words ON syllables.word_id = words.id WHERE leading_consonants IS NOT NULL GROUP BY leading_consonants ORDER BY count DESC"
    
    reviewed_consonants = File.read( Rails.root.join("public/pron_assets/leading_consonants_reviewed.cons") ).split("\n").map(&:strip)
    
    str = ''
    ActiveRecord::Base.connection.execute(sql).each do |consonants, count|
      if reviewed_consonants.include?(consonants)
        next
      end
      str += "#{consonants} : #{count}\n"  
    end
    
    file_path = Rails.root.join("public/pron/consonant_groups/leading_consonants.dump")
    
    create_dir_if_not_exist( file_path )
    
    File.write( file_path  , str)
    
  end
  
  def dump_ending_consonants_list
    
    sql = "SELECT ending_consonants, sum(words.frequency) AS count FROM syllables INNER JOIN words ON syllables.word_id = words.id WHERE ending_consonants IS NOT NULL GROUP BY ending_consonants ORDER BY count DESC"
    
    reviewed_consonants = File.read( Rails.root.join("public/pron_assets/ending_consonants_reviewed.cons") ).split("\n").map(&:strip)
    
    str = ''
    ActiveRecord::Base.connection.execute(sql).each do |consonants, count|
      if reviewed_consonants.include?(consonants)
        next
      end
      str += "#{consonants} : #{count}\n"  
    end
    
    file_path = Rails.root.join("public/pron/consonant_groups/ending_consonants.dump")
    
    create_dir_if_not_exist( file_path )
    
    File.write( file_path  , str)
    
    File.write( file_path, str)
    
  end
  
  def generate_layout(for_development = true)
    
    environment = for_development ? 'development' : 'production'
    html = File.read( Rails.root.join('public/pron_assets/template.html'), &:noblanks )
    html = html.sub('[environment]', environment)
    
    doc = Nokogiri::HTML(html)
    consonant_item_template = doc.at('.consonant_first_menu_item').to_xhtml
    vowel_item_template = doc.at('.vowel_first_menu_item').to_xhtml
    
    valid_consonants.each do |consonant|
      doc.at('.consonant_first_menu_item:last-child').add_next_sibling( consonant_item_template.gsub('[consonant]', consonant) )
    end
    
    valid_vowels.each do |vowel|
      doc.at('.vowel_first_menu_item:last-child').add_next_sibling( vowel_item_template.gsub('[vowel]', vowel) )
    end
    
    doc.at('.consonant_first_menu_item:first-child').remove
    doc.at('.vowel_first_menu_item:first-child').remove
    
    file_path = Rails.root.join("public/pron/layout.html")
    create_dir_if_not_exist( file_path )
    File.write( file_path , doc.to_xhtml(indent:2) )
    
  end
  
  def move_index
    from = Rails.root.join('public/pron_assets/index.html')
    to = Rails.root.join('public/pron/index.html')
    create_dir_if_not_exist(to)
    FileUtils.cp(from, to)
  end

  def create_vowel_first_lists
    valid_vowels.each{ |vowel| create_vowel_first_list(vowel) }.count
  end
  
  def create_consonant_first_lists
    valid_consonants.each{ |consonant| create_consonant_first_list(consonant) }.count
  end
  
  def create_syllable_html_list(syllables, folder, file_name, syllable_field, first_phoneme = '')
    
    html = File.read( Rails.root.join('public/pron/layout.html'), &:noblanks )
    doc = Nokogiri::HTML(html)
    row_template = doc.at('.syllable_row').to_xhtml
    
    syllables.each do |syl, count|
      
      row = row_template.gsub('[syllable]', syl).gsub('[syllable_type]', syllable_field)#.sub('[frequency]', count.to_s)
      doc.at('.syllable_row:last-child').add_next_sibling(row)
      
      words = select_words(syllable_field, syl)
      word_row_template = doc.at('.syllable_row:last-child tr.word_row').to_xhtml
      words.each do |word|
        word_row = word_row_template.gsub('[word]', word.content).sub('[pronunciation]', word.corrected_pronunciation).sub('[first_phoneme]', first_phoneme)
        doc.at('.syllable_row:last-child tr.word_row:last-child').add_next_sibling(word_row)
      end
      doc.at('.syllable_row:last-child tr.word_row:first-child').remove
      
    end
    
    doc.at('.syllable_row:first-child').remove
    
    file_path = Rails.root.join("public/pron/#{folder}/#{file_name}.html")
    create_dir_if_not_exist( file_path )
    File.write( file_path , doc.to_xhtml(indent:2) )
    
    nil
    
  end
  
  def valid_consonants
    Syllable::VALID_CONSONANTS
  end
  
  def valid_vowels
    Syllable::VALID_VOWELS
  end
  
  def extract_vowel(syllable)
    syllable = convert_groups(syllable)
    vowel = syllable.scan( regex "^#{v}").first
    revert_groups(vowel) if !vowel.nil?
  end
  
  def select_valid_sylables(syllables)
    
    valid_syllables = []
    
    syllables.each_pair do |syllable, count|
      converted = convert_vowel_groups(convert_consonant_groups(syllable))
      symbols = converted.split('').map{|sym| revert_vowel_groups(revert_consonant_groups(sym)) }
      if( (symbols - valid_consonants - valid_vowels).length == 0 )
        valid_syllables.push(syllable)
      end
    end
    
    valid = syllables.extract!(*valid_syllables)
    invalid = syllables
    
    {valid: valid, invalid: invalid}
    
  end
  
  def strip_stress_symbols(pron)
    pron.gsub('ˈ', '').gsub('ˌ', '')
  end
  
  def consonants_regex
    '[' + Syllable::CONSONANTS.join('') + ']'
  end
  alias_method :c, :consonants_regex
  
  def vowels_regex
    '[' + Syllable::VOWELS.join('') + ']'
  end
  alias_method :v, :vowels_regex
  
  def end_syllable_consonants_regex
    '[' + Syllable::END_SYLLABLE_CONSONANTS.join('') + ']'
  end
  alias_method :ec, :end_syllable_consonants_regex
  
  def not_end_syllable_consonants_regex
    '[' + (Syllable::CONSONANTS - Syllable::END_SYLLABLE_CONSONANTS).join('') + ']'
  end
  alias_method :nec, :not_end_syllable_consonants_regex
  
  def regex(str)
    Regexp.new(str)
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

  def extract_syllable_trunk_by_dot(pron)
    return pron.split('.')
  end
    
  def extract_first_syllable(pron, put_match = false)
    
    pron = convert_groups(pron)
    
    matches = [
      "^ũə",
      
      "^#{c}#{v}ʳ?(?=#{c}[nl]#{c}?$)",
      #"^#{c}?#{v}ʳ?#{c}(?=#{c}+$)",
      #"^#{c}[nl](?=#{c}$)",
      
      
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
    
    {first_syllable: revert_groups(syllable.to_s), left: revert_groups( pron.sub(syllable, '') )}
    
  end
  
  def convert_groups(pron)
    Syllable::GROUPS_MAP.each_pair do |original_group, converted_group|
      pron = pron.gsub(original_group, converted_group)
    end
    pron
  end
  
  def convert_consonant_groups(pron)
    consonant_groups.each_pair do |original_group, converted_group|
      pron = pron.gsub(original_group, converted_group)
    end
    pron
  end
  
  def convert_vowel_groups(pron)
    vowel_groups.each_pair do |original_group, converted_group|
      pron = pron.gsub(original_group, converted_group)
    end
    
    pron
  end
  
  def revert_groups(converted_pron)
    reverted = converted_pron
    Syllable::GROUPS_MAP.each_pair do |original_group, converted_group|
      reverted = reverted.gsub(converted_group, original_group)
    end
    reverted
  end
  
  def revert_consonant_groups(converted_pron)
    reverted = converted_pron
    consonant_groups.each_pair do |original_group, converted_group|
      reverted = reverted.gsub(converted_group, original_group)
    end
    reverted
  end
  
  def revert_vowel_groups(converted_pron)
    reverted = converted_pron
    vowel_groups.each_pair do |original_group, converted_group|
      reverted = reverted.gsub(converted_group, original_group)
    end
    reverted
  end
  
  def consonant_groups
    Syllable::CONSONANT_GROUPS ||= Syllable::GROUPS_MAP.slice('tʃ', 'dʒ')
  end
  
  def vowel_groups
    Syllable::VOWEL_GROUPS ||= Syllable::GROUPS_MAP.slice('iː', 'ɜː', 'ɑː', 'uː', 'ɔː', 'ɪə', 'eɪ', 'ʊə', 'ɔɪ', 'əʊ', 'eə', 'aɪ', 'aʊ')
  end
  
end