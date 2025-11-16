import gleam/time/calendar.{April, Date}
import todo_list_store
import todo_list.{Entry}

pub fn stores_a_todo_list_in_a_file_and_reads_it_back_test() {
  let list =
    todo_list.new()
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test"))
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test 2"))

  let database = todo_list_store.start()

  database |> todo_list_store.save(list, "cicci")
  
  let result = database |> todo_list_store.read("cicci")

  assert result == list
}
