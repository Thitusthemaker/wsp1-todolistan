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
        @loggedIn = true # placeholders
        @user = {"name" => "admin"} 
        @user_id = 1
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
                                users.id as creator_id,
                                users.username as creator_name
                                FROM relations 
                                JOIN todos
                                ON relations.todo_id = todos.id
                                JOIN users 
                                ON relations.creator_id = creator_id
                                JOIN catagories
                                ON relations.ctgy_id = catagories.id
                                UNION SELECT 
                                catagories.id as cat_id,
                                catagories.name as cat_name
                                FROM catagories')  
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
        ap "TODOS"
        ap @todos
        erb(:'todos/index')
    end
    get "/todos/:id" do |id|
        ap [id,@user_id,id]
        @todo = db.execute('SELECT 
                            todos.name,
                            todos.desc,
                            todos.comp,
                            relations.public,
                            catagories.name as c_name,
                            users.id as creator_id,
                            users.username as creator_name
                            FROM todos 
                            JOIN relations
                            ON relations.todo_id = todos.id
                            JOIN users 
                            ON relations.creator_id = users.id
                            JOIN catagories
                            ON relations.ctgy_id = catagories.id
                            WHERE (todos.id = ? AND users.id = ?) OR (todos.id = ? AND relations.public = 1)',[id,@user_id,id])[0]
        ap "TODO" 
        ap @todo
        erb(:'todos/show')
    end
    

end
