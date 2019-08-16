(function($){
  
  $(function(){
    
    if( $('body').data('environment') == 'development' )
    {
      $('.for_development').show();
      $('table.table.words-table').css({maxWidth: '50%'});
    }
    else
    {
      $('.for_development').hide();
    }
    
    $('body').show();
    
    soundManager.setup({
      url: '/pron/assets/swf/',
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
        });
 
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
        dataType: 'text',
        data: "syllable_type=" + syllable_type + "&" + "syllable=" + syllable + "&" + "first_phoneme=" + first_phoneme + "&" + "word=" + word
      }).done(function(response){
        $this.closest('tr').remove();
        $tbody.append(response);
        $('.for_development').show();
      }).fail(function(error){
        alert('error!');
        console.log(error);
      });
      
    });
    
    $('table.words-table').delegate('button.find-sound', 'click', function(){
      
      var source = $(this).data('source');
      var word = $(this).data('word');
      var $table = $(this).closest('table');
      
      $.ajax({
        method: 'get',
        url: '/words/find_sound',
        dataType: 'text',
        data: {word: word, source: source}
      }).done(function(){
        
        soundManager.destroySound(word);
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
        url: '/pron/sounds/' + word + '.mp3' + '?rand=' + Math.random(),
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