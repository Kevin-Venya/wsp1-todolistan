require 'sinatra'
require 'sinatra/reloader'
require 'sqlite3'
require 'debug'
require 'awesome_print'

class App < Sinatra::Base
  configure :development do
    register Sinatra::Reloader
  end


  def db
    return @db if @db

    @db = SQLite3::Database.new(DB_PATH)
    @db.results_as_hash = true

    return @db
  end

  get '/' do
    @todos = db.execute("SELECT * FROM todos WHERE completed = 0")
    @done_todos = db.execute("SELECT * FROM todos WHERE completed = 1")
  
    erb(:'todos/index')
  end

  get '/todos/:id/edit' do
    id = params[:id]
    @todo = db.execute("SELECT * FROM todos WHERE id = ?", id).first

    erb(:'todos/edit')
  end

  post '/todos/:id/update' do
    id = params[:id]
    name = params[:name]
    description = params[:description]
    completed = params[:completed] ? 1 : 0

    db.execute(
      "UPDATE todos SET name = ?, description = ?, completed = ? WHERE id = ?",
      [name, description, completed, id]
    )

    redirect '/'
  end

  post '/todos/:id/delete' do
    id = params[:id]
    db.execute("DELETE FROM todos WHERE id = ?", id)

    redirect '/'
  end

  get '/todos/new' do
    erb(:'todos/new')
  end

  post '/todos' do
    name = params[:name]
    description = params[:description]

    db.execute(
      "INSERT INTO todos (name, description, completed) VALUES (?, ?, 0)",
      [name, description]
    )

    redirect '/'
  end

  get '/todos/:id' do
    id = params[:id]
    @todo = db.execute("SELECT * FROM todos WHERE id = ?", id).first
  
    erb(:'todos/show')
  end
end