class SyllablesController < ApplicationController
  
  def index
    @url_prefix = "/syllables/list"
  end
  
  def list
        
    @url_prefix = "/syllables/list"
    @syllable_type = params[:syllable_type]
    @first_phoneme = params[:first_phoneme]
    @syllable_type = 'corrected_single_consonant' if @syllable_type == 'consonant_first_syllables'
    @syllable_type = 'corrected_single_vowel' if @syllable_type == 'vowel_first_syllables'
    
    @syllables = {}
    
    if @syllable_type == 'leading_consonants'
      @syllables = Syllable.create_leading_consonants_list(true)
    elsif @syllable_type == 'ending_consonants'
      @syllables = Syllable.create_ending_consonants_list(true)
    elsif @syllable_type == 'corrected_single_consonant'
      @syllables = Syllable.create_consonant_first_list(@first_phoneme, true)
    elsif @syllable_type == 'corrected_single_vowel'
      @syllables = Syllable.create_vowel_first_list(@first_phoneme, true)
    end
    
  end
  
  def create_lists
    
    url_root = "pron" 
    @url_prefix = "/pron"
    
    file_path = Rails.root.join('public', url_root, 'index.html') 
    html = render_to_string(:template => 'syllables/index')
    save_file(file_path, html)
    
    @syllable_type = 'leading_consonants'
    @syllables = Syllable.create_leading_consonants_list(true)
    file_path = Rails.root.join('public', url_root, 'leading_consonants.html') 
    html = render_to_string(:template => 'syllables/list')
    save_file(file_path, html)
    
    @syllable_type = 'ending_consonants'
    @syllables = Syllable.create_ending_consonants_list(true)
    file_path = Rails.root.join('public', url_root, 'ending_consonants.html') 
    html = render_to_string(:template => 'syllables/list')
    save_file(file_path, html)
    
    @syllable_type == 'corrected_single_consonant'
    Syllable::VALID_CONSONANTS.each do |consonant|
      @syllables = Syllable.create_consonant_first_list(consonant, true)
      file_path = Rails.root.join('public', url_root, 'consonant_first_syllables', "#{consonant}.html") 
      html = render_to_string(:template => 'syllables/list')
      save_file(file_path, html)
    end
    
    @syllable_type == 'corrected_single_vowel'
    Syllable::VALID_VOWELS.each do |vowel|
      @syllables = Syllable.create_consonant_first_list(vowel, true)
      file_path = Rails.root.join('public', url_root, 'vowel_first_syllables', "#{vowel}.html") 
      html = render_to_string(:template => 'syllables/list')
      save_file(file_path, html)
    end
    
    render text: 'ok'
    
  end
  
  def add_excluded_syllable
    
    syllable_type = params[:syllable_type]
    syllable = params[:syllable]
    first_phoneme = params[:first_phoneme]
    word = params[:word]
    
    ExcludedSyllable.create!(syllable_type: syllable_type, syllable: syllable, word: word)
    
    #pid = Process.fork
    #if pid.nil? then
    #  # In child
    #  if syllable_type == 'leading_consonants'
    #    Syllable.create_leading_consonants_list
    #  elsif syllable_type == 'ending_consonants'
    #    Syllable.create_ending_consonants_list
    #  elsif syllable_type == 'corrected_single_consonant'
    #    Syllable.create_consonant_first_list(first_phoneme)
    #  elsif syllable_type == 'corrected_single_vowel'
    #    Syllable.create_vowel_first_list(first_phoneme)
    #  end
    #  
    #else
    #  # In parent
    #  Process.detach(pid)
    #end
    
    render json: Syllable.select_words(syllable_type, syllable).last
  end
  
  def save_file(file_path, content)
    
    Syllable.create_dir_if_not_exist( file_path )
    
    File.write( file_path  , content)
    
  end
  
end
