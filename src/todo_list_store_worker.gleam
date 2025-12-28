import gleam/erlang/process.{type Subject}
import gleam/io
import gleam/otp/actor
import gleam/result
import simplifile
import todo_list.{type TodoList}

pub type Message {
  Save(TodoList, list_name: String)
  Read(Subject(TodoList), list_name: String)
  Delete(list_name: String)
}

pub type TodoListDatabaseWorker =
  Subject(Message)

pub fn start() -> TodoListDatabaseWorker {
  let assert Ok(subject) =
    actor.new(Nil)
    |> actor.named(process.new_name("database-worker"))
    |> actor.on_message(handle_message)
    |> actor.start

  subject.data
}

fn handle_message(state: Nil, message: Message) -> actor.Next(Nil, Message) {
  case message {
    Read(subject, list_name) -> {
      let result =
        list_name
        |> to_filename
        |> simplifile.read_bits
        |> result.map(fn(bits) { to_dynamic(bits) })
      case result {
        Error(a) -> {
          echo a
          io.println("Error reading list with name: " <> list_name)
          process.send(subject, todo_list.new())
          actor.continue(state)
        }
        Ok(list) -> {
          process.send(subject, list)
          actor.continue(state)
        }
      }
    }
    Save(list, list_name) -> {
      let result =
        list |> to_binary |> simplifile.write_bits(list_name |> to_filename, _)
      case result {
        Error(a) -> {
          echo a
          actor.continue(state)
        }
        Ok(_) -> actor.continue(state)
      }
    }
    Delete(list_name:) -> {
      let deletion_result = list_name |> to_filename |> simplifile.delete()
      case deletion_result {
        Error(e) -> {
          echo e
          Nil
        }
        Ok(_) -> {
          Nil
        }
      }
      actor.continue(state)
    }
  }
}

pub fn save(server: TodoListDatabaseWorker, list: TodoList, filename: String) {
  actor.send(server, Save(list, filename))
}

pub fn read(server: TodoListDatabaseWorker, filename: String) -> TodoList {
  actor.call(server, waiting: 10, sending: Read(_, filename))
}

pub fn delete(server: TodoListDatabaseWorker, filename: String) {
  actor.send(server, Delete(filename))
}

fn to_filename(list_name: String) -> String {
  { "./todo_lists/" <> list_name <> ".data" }
}

@external(erlang, "erlang", "term_to_binary")
fn to_binary(message: a) -> BitArray

@external(erlang, "erlang", "binary_to_term")
fn to_dynamic(bytes: BitArray) -> TodoList
