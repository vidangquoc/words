class WordsController < ApplicationController
  
  def find_sound
    SoundFinder.find_sound_and_save(params[:word])
    render text: 'ok'
  end
  
end