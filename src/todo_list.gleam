import gleam/dict.{type Dict}
import gleam/dynamic
import gleam/list
import gleam/time/calendar.{type Date}

pub type TodoList {
  TodoList(next_id: Int, entries: Dict(Int, Entry))
}

pub type Entry {
  Entry(date: Date, description: String)
}

pub type Todos =
  List(String)

pub fn new() -> TodoList {
  TodoList(1, dict.new())
}

pub fn add_entry(todo_list: TodoList, entry: Entry) -> TodoList {
  let new_entries = dict.insert(todo_list.entries, todo_list.next_id, entry)

  TodoList(next_id: todo_list.next_id + 1, entries: new_entries)
}

pub fn entries(todo_list: TodoList, date: Date) -> List(Entry) {
  todo_list.entries
  |> dict.values()
  |> list.filter(fn(entry) { entry.date == date })
}

pub fn update_entry(
  todo_list: TodoList,
  id: Int,
  update: fn(Entry) -> Entry,
) -> TodoList {
  case dict.get(todo_list.entries, id) {
    Ok(value) -> {
      let updated =
        todo_list.entries
        |> dict.delete(id)
        |> dict.insert(id, update(value))
      TodoList(..todo_list, entries: updated)
    }
    Error(_) -> todo_list
  }
}
