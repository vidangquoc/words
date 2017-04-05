class WordsController < ApplicationController
  
  def find_sound
    SoundFinder.find_sound_and_save(params[:word], params[:source].to_sym)
    render plain: 'ok'
  end
  
end