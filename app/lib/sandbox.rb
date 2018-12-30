class Sandbox
end

class << Sandbox
  def play
    WordPronunciation.fetch_for('appear')
    WordPronunciation.fetch_for('shoulder')
    WordPronunciation.fetch_for('would')
  end
end