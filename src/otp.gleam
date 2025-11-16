import gleam/erlang/atom
import gleam/dynamic
import todo_list_cache
import gleam/time/calendar.{December, Date}
import todo_list_server

pub fn main() -> Nil {
  
  let cache = todo_list_cache.start()
  let cicci = todo_list_cache.get_todo_list_server(cache, "cicci")
  
  todo_list_server.add_entry(cicci, #(
    Date(12, December, 1986),
    "Happy birthdat",
  ))
  
  let result = todo_list_server.get_entries(cicci, Date(12, calendar.December, 1986))
  echo result
  Nil
}



