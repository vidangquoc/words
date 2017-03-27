class SyllablesController < ApplicationController
  
  def index
    #redirect_to '/pron'
  end
  
  def list
    
    @syllable_type = params[:syllable_type]
    @first_phoneme = params[:first_phoneme]
    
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
  
end
