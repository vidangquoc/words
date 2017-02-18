Word.where(pronunciation_fetched: true).each do |word|
  if(!word.pronunciation.nil? && word.pronunciation != Word.correct_pronunciation(word.pronunciation))
    word.update_attributes pronunciation_fetched: false
    puts "Update for: #{word.content}"
  end
end.count
  
Word.where(pronunciation_fetched: false).where("pronunciation IS NOT NULL").count
Word.where(pronunciation_fetched: true).where("pronunciation IS NULL").count