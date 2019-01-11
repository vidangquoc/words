Rails.application.routes.draw do
  # For details on the DSL available within this file, see http://guides.rubyonrails.org/routing.html
  root to: 'syllables#index'
  get 'words/find_sound' => 'words#find_sound'
  
  post 'syllables/add_excluded_syllable' => 'syllables#add_excluded_syllable'
  get 'syllables/list/:syllable_type.html' => 'syllables#list'
  get 'syllables/list/:syllable_type/:syllable.htm' => 'syllables#list'
  get 'syllables/list/:syllable_type/:first_phoneme.html' => 'syllables#list'
  get 'syllables/list/:syllable_type/:first_phoneme/:syllable.html' => 'syllables#list'
  get 'syllables/create_lists' => 'syllables#create_lists'
  get 'syllables' => 'syllables#index'
  get 'syllables/list' => 'syllables#index'
  
end
