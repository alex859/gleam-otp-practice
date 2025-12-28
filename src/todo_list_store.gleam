import gleam/dict.{type Dict}
import gleam/erlang/process.{type Subject}
import gleam/otp/actor
import todo_list.{type TodoList}
import todo_list_store_worker.{type TodoListDatabaseWorker}

pub type Message {
  GetWorker(Subject(TodoListDatabaseWorker), list_name: String)
}

pub type TodoListDatabase =
  Subject(Message)

pub fn start() -> TodoListDatabase {
  let workers =
    [
      #(0, todo_list_store_worker.start()),
      #(1, todo_list_store_worker.start()),
      #(2, todo_list_store_worker.start()),
      #(3, todo_list_store_worker.start()),
    ]
    |> dict.from_list

  let assert Ok(subject) =
    actor.new(workers)
    |> actor.named(process.new_name("database"))
    |> actor.on_message(handle_message)
    |> actor.start

  subject.data
}

fn handle_message(
  workers: Dict(Int, Subject(todo_list_store_worker.Message)),
  message: Message,
) -> actor.Next(Dict(Int, Subject(todo_list_store_worker.Message)), Message) {
  case message {
    GetWorker(subject, list_name) -> {
      let key = hash(list_name, 4)
      let assert Ok(worker) = dict.get(workers, key)
      process.send(subject, worker)
      actor.continue(workers)
    }
  }
}

pub fn save(server: TodoListDatabase, list: TodoList, filename: String) {
  let worker = actor.call(server, waiting: 10, sending: GetWorker(_, filename))
  todo_list_store_worker.save(worker, list, filename)
}

pub fn read(server: TodoListDatabase, filename: String) -> TodoList {
  let worker = actor.call(server, waiting: 10, sending: GetWorker(_, filename))
  todo_list_store_worker.read(worker, filename)
}

pub fn delete(server: TodoListDatabase, filename: String) {
  let worker = actor.call(server, waiting: 10, sending: GetWorker(_, filename))
  todo_list_store_worker.delete(worker, filename)
}

@external(erlang, "erlang", "phash2")
fn hash(str: String, n: Int) -> Int
