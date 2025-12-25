import gleam/time/calendar.{April, Date, January}
import todo_list.{Entry}
import todo_list_cache
import todo_list_server
import todo_list_store

pub fn populated_cache_test() -> Nil {
  let list =
    todo_list.new()
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test"))
    |> todo_list.add_entry(Entry(Date(2025, April, 1), "Test 2"))
  let database = todo_list_store.start()
  database |> todo_list_store.save(list, "test")

  let cache = todo_list_cache.start()
  let server = cache |> todo_list_cache.get_todo_list_server("test")

  let result = server |> todo_list_server.get_entries(Date(2024, April, 1))
  let expected = [Entry(Date(2024, April, 1), "Test")]

  assert result == expected
}

pub fn empty_cache_test() -> Nil {
  todo_list_store.start() |> todo_list_store.delete("another")
  let cache = todo_list_cache.start()
  let server = cache |> todo_list_cache.get_todo_list_server("another")

  let result = server |> todo_list_server.get_entries(Date(2024, April, 1))
  let expected = []

  assert result == expected
}

pub fn adds_elements_to_newly_created_list_test() -> Nil {
  let cache = todo_list_cache.start()
  let server = cache |> todo_list_cache.get_todo_list_server("happy_list")

  todo_list_server.add_entry(server, #(Date(2024, January, 1), "Happy new year"))

  let result = server |> todo_list_server.get_entries(Date(2024, January, 1))
  let expected = [Entry(Date(2024, January, 1), "Happy new year")]

  todo_list_store.start() |> todo_list_store.delete("happy_list")
  assert result == expected
}
