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
        
  });
  
})(jQuery);