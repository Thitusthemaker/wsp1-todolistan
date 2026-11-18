require 'sqlite3'
require_relative '../config'

db = SQLite3::Database.new(DB_PATH)

puts "Använder databasen: #{DB_PATH}"
puts "🧹 Tar bort gamla tabeller..."
db.execute('DROP TABLE IF EXISTS todos')
db.execute('DROP TABLE IF EXISTS relations')
db.execute('DROP TABLE IF EXISTS users')
db.execute('DROP TABLE IF EXISTS catagories')

puts "🧱 Skapar tabeller..."
db.execute('CREATE TABLE todos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL, 
            desc TEXT,
            comp INTEGER DEFAULT 0 )')

db.execute('CREATE TABLE relations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            todo_id INTEGER, 
            creator_id INTEGER,
            ctgy_id TEXT NOT NULL, 
            shared_user_id INTEGER,
            public INTEGER DEFAULT 0 )') #ctgy_id - catagory

db.execute('CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL, 
            h_pass TEXT NOT NULL)')

db.execute('CREATE TABLE catagories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL)')

puts "🍎 Fyller på med data..."
db.execute('INSERT INTO todos (id, name, desc, comp) VALUES (1, "Köp mjölk", "3 lite mellanmjölk, eko", 1)')
db.execute('INSERT INTO todos (id, name, desc, comp) VALUES (2, "Köp julgran", "En rödgran", 0)')
db.execute('INSERT INTO todos (id, name, desc, comp) VALUES (3, "Pynta gran", "Glöm inte lamporna i granen och tomten", 0)')

db.execute('INSERT INTO catagories (id, name) VALUES (1, "Köpa")')
db.execute('INSERT INTO catagories (id, name) VALUES (2, "Fixa")')
db.execute('INSERT INTO catagories (id, name) VALUES (3, "Göra")')

db.execute('INSERT INTO users (id, username, h_pass) VALUES (1, "admin", "hash")')
db.execute('INSERT INTO users (id, username, h_pass) VALUES (2, "guest1", "hash")')
db.execute('INSERT INTO users (id, username, h_pass) VALUES (3, "guest2", "hash")')

db.execute('INSERT INTO relations (todo_id, creator_id, ctgy_id, shared_user_id, public) VALUES (1,1,1,1,0)')
db.execute('INSERT INTO relations (todo_id, creator_id, ctgy_id, shared_user_id, public) VALUES (2,1,1,1,0)')
db.execute('INSERT INTO relations (todo_id, creator_id, ctgy_id, shared_user_id, public) VALUES (3,1,1,1,1)')

puts "✅ Databasen är seedad!"

#placeholder
# SELECT 
# relations.*,
# todos.id as todos_id,
# todos.*
# FROM relations 
# INNER JOIN todos
# ON todo_id = todos_id
# --WHERE id = 1 