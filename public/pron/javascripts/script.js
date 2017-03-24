(function($){
  
  $(function(){
    
    $('tr.syllable_row div.well').on('click', function(){
      if( ! $(this).next('table').is(':visible') )
      {
        $('tr.syllable_row table').hide();
        $(this).next('table').show();
        
        $('html, body').animate({
            scrollTop: $(this).offset().top - 50
        }, 500);
 
      }
      else
      {
        $(this).next('table').hide();  
      }
    });
    
    $('table.words-table').delegate('button.exclude', 'click', function(){
      
      var syllable_type = $(this).data('syllable-type');
      var syllable = $(this).data('syllable');
      var word = $(this).data('word');
      var first_phoneme = $(this).data('first-phoneme');
      var $tbody = $(this).closest('tbody');
      
      $.ajax({
        method: 'post',
        url: '/syllables/add_excluded_syllable',
        dataType: 'json',
        data: {syllable_type: syllable_type, syllable: syllable, first_phoneme: first_phoneme, word: word}
      }).done(function(words){
        display_words( $tbody, words, syllable_type, syllable, first_phoneme);
      }).fail(function(error){
        alert('error!');
        console.log(error);
      });
      
    });
    
    function display_words($tbody, words, syllable_type, syllable, first_phoneme)
    {
      $tbody.empty();
      for(var i=0; i < words.length; i++)
      {
        
        var word = words[i];
        
        var row = `
          <tr class='word_row' >
            <td>[word]</td>
            <td>[pronunciation]</td>
            <td>
              <button class='exclude' data-word='[word]' data-syllable-type='[syllable_type]' data-syllable='[syllable]' data-first-phoneme='[first_phoneme]' >Exclude</button>
            </td>
          </tr>
        `;
        
        row = row.replace(/\[word\]/g, word.content);
        row = row.replace('[pronunciation]', word.corrected_pronunciation);
        row = row.replace('[syllable_type]', syllable_type);
        row = row.replace('[syllable]', syllable);
        row = row.replace('[first_phoneme]', first_phoneme);
        
        $tbody.append(row);
      }
    }
    
    $('table.words-table').delegate('button.find-sound', 'click', function(){
      
      var word = $(this).data('word');
      
      $.ajax({
        method: 'post',
        url: '/words/find_sound',
        dataType: 'json',
        data: {word: word}
      }).done(function(response){
        alert('done');
        console.log(response);
      }).fail(function(error){
        alert('error!');
        console.log(error);
      });
      
    });
        
  });
  
})(jQuery);