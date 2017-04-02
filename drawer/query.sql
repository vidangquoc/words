SELECT single_consonant, count(*) as count FROM syllables WHERE single_consonant  like 'θ%' GROUP BY single_consonant ORDER BY count desc;

SELECT distinct syllable s, words.corrected_pronunciation pron FROM syllables INNER JOIN words ON syllables.word_id = words.id WHERE s like 'θ' ORDER BY s;

SELECT ending_consonants s, words.content, words.corrected_pronunciation pron FROM syllables INNER JOIN words ON syllables.word_id = words.id WHERE ending_consonants ='nd' AND words.pronunciation_source='macmillandictionary' ORDER BY s limit 20;

SELECT DISTINCT words.frequency, words.id, words.content, syllables.id, syllables.syllable, syllables.corrected_single_consonant FROM words
INNER JOIN syllables
  ON words.id = syllables.word_id
LEFT JOIN excluded_syllables
  ON words.content = excluded_syllables.word
  AND excluded_syllables.syllable_type = 'corrected_single_consonant'
  AND excluded_syllables.syllable = 'jʊ '
WHERE syllables.corrected_single_consonant = 'jʊ' AND excluded_syllables.id IS NULL
ORDER BY words.frequency DESC, words.id ASC
LIMIT 10;



SELECT DISTINCT words.* FROM words
INNER JOIN syllables
  ON words.id = syllables.word_id

WHERE syllables.corrected_single_vowel = 'ɜːg'
ORDER BY words.frequency DESC, words.id ASC
LIMIT 0, 10
