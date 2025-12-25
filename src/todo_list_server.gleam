import gleam/erlang/process.{type Subject}
import gleam/io
import gleam/list
import gleam/otp/actor
import gleam/time/calendar.{type Date}
import todo_list.{type Entry, type TodoList, Entry}
import todo_list_store

pub type TodoListServer =
  Subject(Message)

pub type Message {
  AddEntry(entry: #(Date, String))
  GetEntries(Subject(List(Entry)), date: Date)
}

pub fn start(
  name: String,
  database: Subject(todo_list_store.Message),
) -> TodoListServer {
  let stored = todo_list_store.read(database, name)
  io.println("Initialising server for list: " <> name)
  echo stored
  let assert Ok(subject) =
    actor.new(#(name, stored, database))
    |> actor.on_message(handle_message)
    |> actor.start
  subject.data
}

fn handle_message(
  state: #(String, TodoList, Subject(todo_list_store.Message)),
  message: Message,
) -> actor.Next(#(String, TodoList, Subject(todo_list_store.Message)), Message) {
  let #(name, the_list, database) = state
  case message {
    AddEntry(entry) -> {
      let new_list = the_list |> todo_list.add_entry(Entry(entry.0, entry.1))
      database |> todo_list_store.save(new_list, name)
      actor.continue(#(name, new_list, database))
    }
    GetEntries(subject, date) -> {
      let entries = the_list |> todo_list.entries(date)
      process.send(subject, entries)
      actor.continue(state)
    }
  }
}

pub fn add_entry(server: TodoListServer, entry: #(Date, String)) {
  actor.send(server, AddEntry(entry))
}

pub fn get_entries(server: TodoListServer, date: Date) -> List(Entry) {
  actor.call(server, waiting: 10, sending: GetEntries(_, date))
}
