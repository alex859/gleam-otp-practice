import gleam/dict.{type Dict}
import gleam/erlang/process.{type Subject}
import gleam/otp/actor
import todo_list_server.{type TodoListServer}
import todo_list_store

pub type TodoListCache =
  Subject(Message)

pub type Message {
  GetTodoList(Subject(TodoListServer), name: String)
}

pub fn start() -> TodoListCache {
  let database = todo_list_store.start()
  todo_list_store.start()
  let assert Ok(subject) =
    actor.new(#(database, dict.new()))
    |> actor.on_message(handle_message)
    |> actor.start
  subject.data
}

fn handle_message(
  current_state: #(
    Subject(todo_list_store.Message),
    Dict(String, TodoListServer),
  ),
  message: Message,
) -> actor.Next(
  #(Subject(todo_list_store.Message), Dict(String, TodoListServer)),
  Message,
) {
  let #(database, current_cache) = current_state
  case message {
    GetTodoList(subject, name) -> {
      case dict.get(current_cache, name) {
        Error(_) -> {
          let new_server = todo_list_server.start("name", database)
          let new_state = dict.insert(current_cache, name, new_server)
          process.send(subject, new_server)
          actor.continue(#(database, new_state))
        }
        Ok(current_server) -> {
          process.send(subject, current_server)
          actor.continue(current_state)
        }
      }
    }
  }
}

pub fn get_todo_list_server(
  cache: TodoListCache,
  name: String,
) -> TodoListServer {
  actor.call(cache, waiting: 10, sending: GetTodoList(_, name))
}
