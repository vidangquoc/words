class Sandbox
end

class << Sandbox
  def play
    WordPronunciation.fetch_for('appear')
  end
end