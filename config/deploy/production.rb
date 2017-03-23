set :deploy_to, "/home/deployer/www/words"
set :stage, :production
set :branch, 'master'
set :ssh_options, { user: 'deployer' }

role :app, 'pron.encake.com'
role :web, 'pron.encake.com'
role :db, 'pron.encake.com'
role :worker, 'pron.encake.com'