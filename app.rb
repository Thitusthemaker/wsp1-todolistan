require 'debug'
require "awesome_print"

@user_id = 1 
class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end
    before do 
        @loggedIn = false
    end

    get '/418' do
        status 418
        # erb(:'todos/418')
        return { error: "418 I'm a teapot" }.to_json
    end

    get '/' do        
        redirect "/todos"
    end
    get '/todos' do
        if @loggedIn == true    
            @todos = db.execute('SELECT 
                                todos.name,
                                todos.desc,
                                todos.comp,
                                relations.public,
                                catagories.name as c_name,
                                users.id as creator_id
                                FROM relations 
                                JOIN todos
                                ON relations.todo_id = todos.id
                                JOIN users 
                                ON relations.creator_id = creator_id
                                JOIN catagories
                                ON relations.ctgy_id = catagories.id')  
        else
            @todos = db.execute('SELECT 
                                todos.name,
                                todos.desc,
                                todos.comp,
                                relations.public,
                                catagories.name as c_name,
                                users.id as creator_id,
                                users.username as creator_name
                                FROM relations 
                                JOIN todos
                                ON relations.todo_id = todos.id
                                JOIN users 
                                ON relations.creator_id = creator_id
                                JOIN catagories
                                ON relations.ctgy_id = catagories.id
                                WHERE relations.public = 1')
        end 
        ap @todos
        erb(:'todos/index')
    end

end
