import gleam/otp/actor
import gleam/dict.{type Dict}
import todo_list_server
import gleam/erlang/process.{type Subject}

pub fn start() -> Subject(Message) {
  let assert Ok(subject) =
    actor.new(dict.new())
    |> actor.on_message(handle_message)
    |> actor.start
  subject.data
}

fn handle_message(
  current_state: Dict(String, TodoListServer),
  message: Message
) -> actor.Next(Dict(String, TodoListServer), Message) {
  case message {
    GetTodoList(subject, name) -> {
      case dict.get(current_state, name) {
        Error(_) -> {
          let new_server = todo_list_server.start()
          let new_state = dict.insert(current_state, name, new_server)
          process.send(subject, new_server)
          actor.continue(new_state)
        }
        Ok(current_server) -> {
          process.send(subject, current_server)
          actor.continue(current_state)
        }
      }
    }
  }
}

pub type Message {
  GetTodoList(Subject(TodoListServer), name: String)
}

type TodoListServer = Subject(todo_list_server.Message)