class Sandbox
end

class << Sandbox
  def play
    #WordPronunciation.fetch_for('appear')
    #WordPronunciation.fetch_for('shoulder')
    #WordPronunciation.fetch_for('would')
    #puts Word.correct_pronunciation('fɪˈzɪʃ.ʳn')
    puts Syllable.extract_syllables('kəˌmjuːnɪˈkeɪʃnz').inspect
    #puts Syllable.extract_syllables('ˌækjəˈzeɪʃən').inspect
    #puts Syllable.extract_syllables('keɪʃnz').inspect    
    puts Syllable.extract_syllables('ˈspeʃəlaɪzd').inspect
    puts Syllable.extract_syllables('ænd').inspect
  end
end