import gleam/dict.{type Dict}
import gleam/time/calendar.{type Date}

pub type TodoList =
  Dict(Date, Todos)

pub type Todos =
  List(String)

pub fn new() -> TodoList {
  dict.new()
}

pub fn add_entry(d: TodoList, entry: #(Date, String)) -> TodoList {
  let current = get(d, entry.0)
  d |> dict.insert(entry.0, [entry.1, ..current])
}

pub fn get(list: TodoList, date: Date) -> Todos {
  case dict.get(list, date) {
    Ok(str) -> str
    Error(_) -> []
  }
}
