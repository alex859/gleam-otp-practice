import todo_list_cache
import gleam/otp/actor
import gleam/time/calendar.{December, Date}
import todo_list_server.{GetEntries}

pub fn main() -> Nil {
  let cache = todo_list_cache.start()
  let todo_list_server = actor.call(cache, waiting:10, sending: todo_list_cache.GetTodoList(_, "cicci"))
  
  actor.send(
    todo_list_server,
    todo_list_server.AddEntry(#(
      Date(12, December, 1986),
      "Happy birthdat",
    )),
  )
  
  let result = actor.call(todo_list_server, waiting: 10, sending: GetEntries(_, Date(12, calendar.December, 1986)))
  
  echo result

  Nil
}
