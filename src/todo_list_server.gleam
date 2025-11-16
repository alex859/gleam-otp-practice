import gleam/erlang/process.{type Subject}
import gleam/otp/actor
import gleam/time/calendar.{type Date}
import todo_list.{type Entry, type TodoList, Entry}

pub fn start() -> TodoListServer {
  let assert Ok(subject) =
    actor.new(todo_list.new())
    |> actor.on_message(handle_message)
    |> actor.start
  subject.data
}

fn handle_message(
  state: TodoList,
  message: Message,
) -> actor.Next(TodoList, Message) {
  case message {
    AddEntry(entry:) -> {
      state |> todo_list.add_entry(Entry(entry.0, entry.1)) |> actor.continue
    }
    GetEntries(subject, date) -> {
      let entries = todo_list.entries(state, date)
      process.send(subject, entries)
      actor.continue(state)
    }
  }
}

pub fn add_entry(server: TodoListServer, entry: #(Date, String)) {
  actor.send(
    server,
    AddEntry(entry),
  )
}

pub fn get_entries(server: TodoListServer, date: Date) -> List(Entry) {
  actor.call(server, waiting: 10, sending: GetEntries(_, date))
}

pub type Message {
  AddEntry(entry: #(Date, String))
  GetEntries(Subject(List(Entry)), date: Date)
}

pub type TodoListServer = Subject(Message)