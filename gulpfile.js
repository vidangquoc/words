var gulp = require('gulp');
var argv = require('yargs').argv;
var googleTTS = require('google-tts-api');

gulp.task('google_tts', function(){
  text = argv.t
  googleTTS(text, 'en', 1)   // speed normal = 1 (default), slow = 0.24 
  .then(function (url) {
    console.log(url); // https://translate.google.com/translate_tts?... 
  })
  .catch(function (err) {
    console.error(err.stack);
  });  
})