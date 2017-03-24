(function($){
  
  $(function(){
    
    if( $('body').data('environment') == 'development' )
    {
      $('td.for_development').show();
    }
    
    soundManager.setup({
      url: '/pron_assets/swf/',
      flashVersion: 9,
      preferFlash: false, // prefer 100% HTML5 mode, where both supported
      onready: function() {
        console.log('SM2 ready!');
      },
      ontimeout: function() {
        console.log('SM2 init failed!');
      },
      defaultOptions: {
        // set global default volume for all sound objects
        volume: 33
      }
    });
    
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
      var $this = $(this);
      
      $.ajax({
        method: 'post',
        url: '/syllables/add_excluded_syllable',
        dataType: 'json',
        data: {syllable_type: syllable_type, syllable: syllable, first_phoneme: first_phoneme, word: word}
      }).done(function(word){
        $this.closest('tr').remove();
        if(word)
        {
          append_word( $tbody, word, syllable_type, syllable, first_phoneme);  
        }
      }).fail(function(error){
        alert('error!');
        console.log(error);
      });
      
    });
    
    function append_word($tbody, word, syllable_type, syllable, first_phoneme)
    {
        var row = `
          <tr class='word_row' >
            <td>[word]</td>
            <td>[pronunciation]</td>
            <td>
              <a class="play-sound" data-word='[word]' id='play_sound_[word]'><i class='glyphicon glyphicon-play-circle'></i></a>
            </td>
            <td class='for_development'>
              <button class="find-sound btn btn-default" data-word='[word]'>Find Sound</button>
            </td>
            <td class='for_development'>
              <button class='exclude' data-word='[word]' data-syllable-type='[syllable_type]' data-syllable='[syllable]' data-first-phoneme='[first_phoneme]' >Exclude</button>
            </td>
          </tr>
        `;
        
        row = row.replace(/\[word\]/g, word.content);
        row = row.replace('[pronunciation]', word.corrected_pronunciation);
        row = row.replace('[syllable_type]', syllable_type);
        row = row.replace('[syllable]', syllable);
        row = row.replace('[first_phoneme]', first_phoneme);
        
        $row = $(row);
        
        $tbody.append($row);
        
        $('td.for_development', $row).show();
    }
    
    $('table.words-table').delegate('button.find-sound', 'click', function(){
      
      var word = $(this).data('word');
      var $table = $(this).closest('table');
      
      $.ajax({
        method: 'get',
        url: '/words/find_sound',
        dataType: 'text',
        data: {word: word}
      }).done(function(){
        
        load_sound(word, true, $table);
        
      }).fail(function(error){
        console.log(error);
      });
      
    });
    
    $('table.words-table').delegate('a.play-sound', 'click', function(){
      var word = $(this).data('word');
      play_sound( word, $(this).closest('table') );
      load_sounds( $(this).closest('table') );
    });
    
    function load_sounds($in_table)
    {
      if( !$in_table.data('sounds_loaded') ){
        $('.play-sound', $in_table).each(function(){
          var word = $(this).data('word');
          load_sound(word, false, $in_table);
        });
        $in_table.data('sounds_loaded', true);
      }
    }
    
    function load_sound(word, autoplay, $in_table)
    {
      
      autoplay = autoplay || false;
      
      soundManager.createSound({
        id: word,
        url: '/pron/sounds/' + word + '.mp3',
        autoLoad: true,
        autoPlay: autoplay,
        onload: function(success) {
          if( success )
          {
            $( "#play_sound_" + word + ' i', $in_table).show();
          }
          else
          {
            $( "#play_sound_" + word + ' i', $in_table).hide();
            soundManager.destroySound(word);
          }
        },
        volume: 50
      });
      
    }
    
    function play_sound(word)
    {
      var sound = soundManager.getSoundById(word);

      if(sound)
      {
        soundManager.play(word);
      }
      else
      {
        load_sound(word, true);  
      }
    }
        
  });
  
})(jQuery);