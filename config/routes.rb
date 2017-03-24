Rails.application.routes.draw do
  # For details on the DSL available within this file, see http://guides.rubyonrails.org/routing.html
  root to: 'syllables#index'
  post 'syllables/add_excluded_syllable' => 'syllables#add_excluded_syllable'
  get 'words/find_sound' => 'words#find_sound'
  
end
