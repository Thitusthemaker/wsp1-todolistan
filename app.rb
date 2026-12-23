require 'debug'
require "awesome_print"
require "securerandom"
require "digest"
require "sinatra/contrib"
require "sinatra/base"
require "sinatra/cookies"


class App < Sinatra::Base
    register Sinatra::Reloader
    helpers Sinatra::Cookies
    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end
    def getTodo(id = false, restriced = true, byuser = false)
        ap @user
        user_id = @user == nil ? 0 : @user["id"]
        if byuser
            return db.execute(' SELECT 
                                todos.name,
                                todos.desc,
                                todos.comp,
                                todos.id,
                                relations.public,
                                catagories.name as c_name,
                                catagories.id as c_id,
                                users.id as creator_id,
                                users.username as creator_name
                                FROM relations 
                                JOIN todos
                                ON relations.todo_id = todos.id
                                JOIN users 
                                ON relations.creator_id = users.id
                                JOIN catagories
                                ON relations.ctgy_id = catagories.id
                                WHERE creator_id = ?', byuser)
        end
        if restriced   
            if @logedIn == false
                
            end
            if id == false
                return db.execute(' SELECT 
                                    todos.name,
                                    todos.desc,
                                    todos.comp,
                                    todos.id,
                                    relations.public,
                                    catagories.name as c_name,
                                    catagories.id as c_id,
                                    users.id as creator_id,
                                    users.username as creator_name
                                    FROM relations 
                                    JOIN todos
                                    ON relations.todo_id = todos.id
                                    JOIN users 
                                    ON relations.creator_id = users.id
                                    JOIN catagories
                                    ON relations.ctgy_id = catagories.id
                                    WHERE relations.creator_id = ? OR relations.public = 1',user_id)
                
            else
                return db.execute('SELECT
                                    todos.name,
                                    todos.desc,
                                    todos.comp,
                                    todos.id,
                                    relations.public,
                                    catagories.name as c_name,
                                    catagories.id as c_id,
                                    users.id as creator_id,
                                    users.username as creator_name
                                    FROM relations 
                                    JOIN todos
                                    ON relations.todo_id = todos.id
                                    JOIN users 
                                    ON relations.creator_id = users.id
                                    JOIN catagories
                                    ON relations.ctgy_id = catagories.id
                                    WHERE (todos.id = ? AND users.id = ?) OR (todos.id = ? AND relations.public = 1)',[id,user_id,id])[0] 
            end                         
        else
            if id == false 
                return db.execute('SELECT 
                                todos.name,
                                todos.desc,
                                todos.comp,
                                todos.id,
                                relations.public,
                                catagories.name as c_name,
                                catagories.id as c_id,
                                users.id as creator_id,
                                users.username as creator_name
                                FROM relations 
                                JOIN todos
                                ON relations.todo_id = todos.id
                                JOIN users 
                                ON relations.creator_id = users.id
                                JOIN catagories
                                ON relations.ctgy_id = catagories.id')
            end
            return db.execute('SELECT 
                                todos.name,
                                todos.desc,
                                todos.comp,
                                todos.id,
                                relations.public,
                                catagories.name as c_name,
                                catagories.id as c_id,
                                users.id as creator_id,
                                users.username as creator_name
                                FROM relations 
                                JOIN todos
                                ON relations.todo_id = todos.id
                                JOIN users 
                                ON relations.creator_id = users.id
                                JOIN catagories
                                ON relations.ctgy_id = catagories.id
                                WHERE todos.id = ?',id)[0]
        end
    end
    def getCatagories
        return db.execute('SELECT 
                                catagories.id,
                                catagories.name
                                FROM catagories')
    end
    before do 
        @logedIn = false
        s_id = cookies[:session_id]

        @user = db.execute('SELECT pointer, users.* 
                            FROM sessionids 
                            INNER JOIN users ON pointer = users.id WHERE session = ?', s_id)[0]

        ap @user

        if @user != nil
            @logedIn = true
        else
            break
        end
        
        ap @logedIn
        ap @user
        
    end

    get '/418' do
        status 418
        return {error: "418 I'm a teapot"}.to_json
    end
    get '/catagories' do #han inte implementera
        redirect '/418'
    end

    get '/' do        
        redirect "/todos"
    end
    get '/me' do
        if @logedIn == false
            redirect '/418'
        end
        todos = getTodo(false,false,@user["id"])
        @catagories = getCatagories
        @sortedtodos = {}
        @done = []
        todos.each do |todo|
            if todo["comp"] == 1 
                @done << todo
            else
                @sortedtodos.has_key?(todo["c_name"]) ? @sortedtodos[todo["c_name"]] << todo : @sortedtodos[todo["c_name"]] = [todo]
            end
        end
        erb(:'todos/me')
    end
    get '/todos' do
        
        todos = getTodo(false)
        @catagories = getCatagories
        @sortedtodos = {}
        @done = []
        todos.each do |todo|
            if todo["comp"] == 1 
                @done << todo
            else
                @sortedtodos.has_key?(todo["c_name"]) ? @sortedtodos[todo["c_name"]] << todo : @sortedtodos[todo["c_name"]] = [todo]
            end
        end
        # ap todos
        erb(:'todos/index')
    end

    get "/todos/:id" do |id|
        
        @todo = getTodo(id)
        # ap "TODO" 
        ap @todo
        erb(:'todos/show')
    end

    post '/todos' do 
        ap params
        if @logedIn
            db.execute('INSERT INTO todos (name,desc,comp) values (?,?,0)',[params["name"],params["desc"]])
            todo_id = db.last_insert_row_id
            ap todo_id
            db.execute('INSERT INTO relations (todo_id, creator_id, ctgy_id, shared_user_id, public) VALUES (?,?,?,?,?)',[todo_id,@user["id"],params["cata"],"",params["public"]])
        end
        redirect '/todos'
    end
    
    post '/todos/:id/update' do |id| 
        if @logedIn == false
            redirect '/access_denied'
        end
        db.execute('UPDATE todos 
                    SET 
                        name = ?, 
                        desc = ?, 
                        comp = ? 
                    FROM relations
                    WHERE relations.todo_id = todos.id  AND todos.id = ? AND relations.creator_id = ?',[params["name"],params["desc"],params["comp"],id,@user["id"]]) 
        db.execute('UPDATE relations
                    SET 
                        ctgy_id = ?,
                        public = ?
                    WHERE relations.todo_id = ? AND relations.creator_id = ?',[params["cata"],params["public"],id,@user["id"]])
        redirect "/todos/#{id}"
    end

    post '/todos/:id/delete' do |id|
        if @logedIn
            db.transaction do 
                db.execute('DELETE FROM relations WHERE todo_id = ? AND creator_id = ?',[id,@user["id"]])     
                if db.changes > 0
                    db.execute('DELETE FROM todos WHERE id = ?', id)
                end
            end
        end
       
        redirect "/todos"
    end

    get "/todos/:id/edit" do |id|
        @todo = getTodo(id)
        @catagories = getCatagories
        erb(:'todos/edit')

    end
    post "/todos/:id/finish" do |id|
        if @logedIn == false
            redirect '/access_denied'
        end
        db.execute('UPDATE todos
                    SET
                        comp = 1
                    FROM relations 
                    WHERE todos.id = ? AND (relations.creator_id = ? OR relations.public = 1)', [id,@user["id"]])
                    redirect '/todos'
    end 
    post "/todos/:id/unfinish" do |id|
        if @logedIn == false
            redirect '/access_denied'
        end
        db.execute('UPDATE todos
                    SET
                        comp = 0
                    FROM relations 
                    WHERE todos.id = ? AND (relations.creator_id = ? OR relations.public = 1)', [id,@user_id])
                    redirect '/todos'
    end 
    get '/access_denied' do
        erb(:"/todos/access_denied")
    end
    get '/login' do
        erb(:"/todos/login")
    end
    post '/login' do
        # ap params
        user = db.execute('SELECT * FROM users where username = ?',params["username"])[0]
        # ap user
        unless user
            ap "login : Invalid username."
            status 401
            redirect '/access_denied'
        end
        req_h_pass = Digest::MD5.hexdigest params["password"]
        # ap req_h_pass
        if user["h_pass"] == req_h_pass 
            ap "Logged in as #{user["id"]}"
            session_id = SecureRandom.hex(20)
            db.execute('INSERT INTO sessionids (pointer, session) VALUES (?,?)',[user['id'],session_id])
            cookies[:session_id] = session_id
            redirect '/todos' 
        else
            ap "login : Invalid password."
            ap "Failed credentials, user = #{user["id"]}, failedPassword = #{params["password"]}"
            ap req_h_pass
            ap user["h_pass"]
            status 401
            redirect '/access_denied'
        end
    end
    post '/logout' do
        s_id = cookies[:session_id]
        db.execute('DELETE from sessionids WHERE session = ?',s_id)
        redirect '/todos'
    end
    get '/createaccount' do
        erb(:"todos/createaccount")
    end
    post '/createaccount' do 
        username = params["name"]
        unhashed_pass = params["nonh_pass"]
        checkuser = db.execute('SELECT * FROM users WHERE username = ?', username)[0]
        if checkuser != nil
            ap "Creating Account Failed : Username already exists."
            status 401
            erb(:"todos/failedcreate") 
        else
            h_pass = Digest::MD5.hexdigest unhashed_pass
            db.execute('INSERT INTO users (username, h_pass) VALUES (?,?)',[username,h_pass])
            ap "Created account #{username}"
            redirect '/login'
        end
        
    end

end
