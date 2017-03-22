SELECT single_consonant, count(*) as count FROM syllables WHERE single_consonant  like 'θ%' GROUP BY single_consonant ORDER BY count desc;

SELECT distinct syllable s, words.corrected_pronunciation pron FROM syllables INNER JOIN words ON syllables.word_id = words.id WHERE s like 'θ' ORDER BY s;

SELECT ending_consonants s, words.content, words.corrected_pronunciation pron FROM syllables INNER JOIN words ON syllables.word_id = words.id WHERE ending_consonants ='nd' AND words.pronunciation_source='macmillandictionary' ORDER BY s limit 20;