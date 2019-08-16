class SyllablesController < ApplicationController
  
  def index
    @url_prefix = "/syllables/list"
  end
  
  def list
        
    @url_prefix = "/syllables/list"
    @syllable_type = params[:syllable_type]
    @first_phoneme = params[:first_phoneme]
    @syllable_column = @syllable_type if @syllable_type == 'leading_consonants' || @syllable_type == 'ending_consonants'
    @syllable_column = 'corrected_single_consonant' if @syllable_type == 'consonant_first_syllables' 
    @syllable_column = 'corrected_single_vowel' if @syllable_type == 'vowel_first_syllables'
    @syllable_column = 'corrected_consonant_vowel_consonant' if @syllable_type == 'triple_syllables'
    @syllable_column = 'corrected_single_consonant_last' if @syllable_type == 'consonant_last_syllables'
    @syllable = params[:syllable]
    
    @syllables = {}
    
    if @syllable.nil?
    
      if @syllable_type == 'leading_consonants'
        @syllables = Syllable.create_leading_consonants_list(true)
      elsif @syllable_type == 'ending_consonants'
        @syllables = Syllable.create_ending_consonants_list(true)
      elsif @syllable_type == 'consonant_first_syllables'
        @syllables = Syllable.create_consonant_first_list(@first_phoneme, true)
      elsif @syllable_type == 'vowel_first_syllables'
        @syllables = Syllable.create_vowel_first_list(@first_phoneme, true)
      elsif @syllable_type == 'triple_syllables'
        @syllables = Syllable.create_triple_syllable_list(@first_phoneme, true)
      else @syllable_type == 'consonant_last_syllables'
        @syllables = Syllable.create_consonant_last_list(@first_phoneme, true)
      end
    
    else
  
      @syllables = {@syllable => 0}
    
    end
  
    
  end
  
  def create_lists
    
    url_root = "pron" 
    @url_prefix = "/pron"
    @env = 'production'
    
    file_path = Rails.root.join('public', url_root, 'index.html') 
    html = render_to_string(:template => 'syllables/index')
    save_file(file_path, html)
   
    @syllable_column = 'leading_consonants'
    @syllables = Syllable.create_leading_consonants_list(true)
    file_path = Rails.root.join('public', url_root, 'leading_consonants.html') 
    html = render_to_string(:template => 'syllables/list')
    save_file(file_path, html)
    
    @syllable_column = 'ending_consonants'
    @syllables = Syllable.create_ending_consonants_list(true)
    file_path = Rails.root.join('public', url_root, 'ending_consonants.html') 
    html = render_to_string(:template => 'syllables/list')
    save_file(file_path, html)
    
    @syllable_column = 'corrected_single_consonant'
    Syllable::VALID_CONSONANTS.each do |consonant|
      @syllables = Syllable.create_consonant_first_list(consonant, true)
      @first_phoneme = consonant
      file_path = Rails.root.join('public', url_root, 'consonant_first_syllables', "#{consonant}.html") 
      html = render_to_string(:template => 'syllables/list')
      save_file(file_path, html)
    end
    
    @syllable_column = 'corrected_single_vowel'
    Syllable::VALID_VOWELS.each do |vowel|
      @syllables = Syllable.create_vowel_first_list(vowel, true)
      @first_phoneme = vowel
      file_path = Rails.root.join('public', url_root, 'vowel_first_syllables', "#{vowel}.html") 
      html = render_to_string(:template => 'syllables/list')
      save_file(file_path, html)
    end
    
    @syllable_column = 'corrected_consonant_vowel_consonant'
    Syllable::VALID_CONSONANTS.each do |consonant|
      @syllables = Syllable.create_triple_syllable_list(consonant, true)
      @first_phoneme = consonant
      file_path = Rails.root.join('public', url_root, 'triple_syllables', "#{consonant}.html") 
      html = render_to_string(:template => 'syllables/list')
      save_file(file_path, html)
    end
    
    @syllable_column = 'corrected_single_consonant_last'
    Syllable::VALID_CONSONANTS.each do |consonant|
      @syllables = Syllable.create_consonant_last_list(consonant, true)
      @first_phoneme = consonant
      file_path = Rails.root.join('public', url_root, 'consonant_last_syllables', "#{consonant}.html") 
      html = render_to_string(:template => 'syllables/list')
      save_file(file_path, html)
    end
    
    render plain: 'ok'
    
  end
  
  def add_excluded_syllable
    
    syllable_type = params[:syllable_type]
    syllable = params[:syllable]
    first_phoneme = params[:first_phoneme]
    word = params[:word]
    
    ExcludedSyllable.create!(syllable_type: syllable_type, syllable: syllable, word: word)
      
    word = Syllable.select_words(syllable_type, syllable, Syllable::NUMBER_OF_EXAMPLES - 1, 1).first
    if !word.nil?
      render :partial => 'word', :locals => {syllable_type: syllable_type, first_phoneme: first_phoneme, syl: syllable, word: word}
    else
      render plain: ''
    end
  
  end

  private 
  
  def save_file(file_path, content)
    
    Syllable.create_dir_if_not_exist( file_path )
    
    File.write( file_path  , content)
    
  end
  
end
