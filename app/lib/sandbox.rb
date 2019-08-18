class Sandbox
end

class << Sandbox
  def play
    #WordPronunciation.fetch_for('appear')
    #WordPronunciation.fetch_for('shoulder')
    #WordPronunciation.fetch_for('would')
    #WordPronunciation.fetch_for('physician')    
    #WordPronunciation.fetch_for('communications')      
    #puts Word.correct_pronunciation('fɪˈzɪʃ·ʳn')
    #puts Syllable.extract_syllables('kəˌmjuːnɪˈkeɪʃnz').inspect
    #puts Syllable.extract_syllables('ˌækjəˈzeɪʃən').inspect
    #puts Syllable.extract_syllables('keɪʃnz').inspect    
    #puts Syllable.extract_syllables('ˈspeʃəlaɪzd').inspect
    #puts Syllable.extract_syllables('ænd').inspect
    #puts Syllable.extract_syllables('fɪˈzɪʃ.(ə)n').inspect    
    #puts Syllable.send(:extract_syllable_trunk_by_dot, 'ˈnæʃ.ʳn.ʳl');
    #puts Syllable.standadize_syllable('ʃ(ə)nz');
    #s = Syllable.new(syllable: 'tʃuː');
    #s = Syllable.new(syllable: 'ʃətʃ');
    #s.parse_syllables; puts s.attributes.slice('consonant', 'single_consonant', 'vowel', 'single_vowel', 'leading_consonants', 'ending_consonants', 'consonant_vowel_consonant', 'single_consonant_last')
    
    #html = File.read(Rails.root.join('test', 'files', 'sample_htmls', "cambridge_dictionary_lovely.html"))
    #WordPronunciation.send(:contract_cambridge_html_page, html);
    
    #Url.send(:scraw_next_url)

    #Gambler.play
    #Gambler.play_series
    
    #SoundFinder.send(:fetch_sound_source_from_cambridge_dictionary, 'directory')
    SoundFinder.find_sound_and_save('solitaire', :cambridge);
    #Syllable.select_words('corrected_consonant', 'dʌ').each do |word|
    #  puts "#{word.content}, #{word.frequency}"
    #end
    
  end
  
end