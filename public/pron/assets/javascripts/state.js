(function($){
  
  $(function(){
    
    $(window).on('scroll', function(){
      store_current_state();
    });
    
    $('tr.syllable_row div.well').on('click', function(){
      
      setTimeout(function(){
        $visible_table = $('tr.syllable_row table:visible');
        if( $visible_table.length === 0)
        {
          store_current_state('close');
        }
        else
        {
          var open_syllable = $visible_table.closest('tr.syllable_row').data('syllable');
          store_current_state(open_syllable);
        }
      }, 300);
      
    });
    
    $('#go_to_last_visited_page').on('click', function(){
       window.location.href = get_stored_path();
    });
    
    if( ! is_index() ){
      load_state();
    }
    else
    {
      var stored_path = get_stored_path();
      if(stored_path)
      {
        $('#go_to_last_visited_page').show();
      }
    }
    
  });
  
  var is_index = function()
  {
    var path = window.location.pathname; 
    return ( path.indexOf('.htm') === -1 || path.indexOf('index.htm') !== -1 );
  };
  
  var get_stored_path = function(){
    var state = Storages.localStorage.get('state') || {};
    return state.path;
  };
  
  function store_current_state(syllable)
  {
    syllable = syllable || null;
    storage=Storages.localStorage;
    
    var state = storage.get('state') || {};
    state.path = window.location.pathname;
    if(syllable)
    {
      if(syllable == 'close')
      {
        state.open_syllable = null;
      }
      else
      {
        state.open_syllable = syllable;
      }
    }
    
    var top_visible_syllable = specify_top_visible_syllable();
    state.top_visible_syllable = top_visible_syllable[0];
    state.top_visible_syllable_offset = top_visible_syllable[1];
    
    storage.set('state', state);
    
  }
  
  function load_state()
  {
    var storage=Storages.localStorage;
    var state = storage.get('state');
    if( state && state.path == window.location.pathname)
    {
      if(state.open_syllable)
      {
        $('#' + state.open_syllable + '_toggler').find('div.well').next('table').show();
        
        if(state.top_visible_syllable)
        {
          var $top_visible_syllable = $('#' + state.top_visible_syllable + '_toggler');
          var scroll = $top_visible_syllable.offset().top - 50;
          setTimeout(function(){
            window.scrollTo(0, scroll);
          }, 300);
          
        }
        
      }
      
    }
    else
    {
      storage.set('state', {});
    }
  }
  
  window.specify_top_visible_syllable = function()
  {
    var current_syllable = null;
    var scroll_top = $(document).scrollTop();
    var top_bar_height = $('.navbar-fixed-top').height();
    var offset_from_top_bar_ratio = 0;
    
    $('tr.syllable_row').each(function(){
      $tr = $(this);
      var offset_from_top_bar = $tr.offset().top - scroll_top - top_bar_height;
      if( offset_from_top_bar < 0 )
      {
        offset_from_top_bar_ratio = Math.abs(offset_from_top_bar/$tr.height());
        current_syllable = $tr.data('syllable');
      }
    });
    
    return [current_syllable, offset_from_top_bar_ratio];
  };
  
})(jQuery);