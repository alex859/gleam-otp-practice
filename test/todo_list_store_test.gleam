import gleam/time/calendar.{April, Date}
import todo_list_store
import todo_list.{Entry}

pub fn stores_a_todo_list_in_a_file_and_reads_it_back_test() {
  let list =
    todo_list.new()
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test"))
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test 2"))

  todo_list_store.save(list, "/tmp/file.some")
  let result = todo_list_store.read("/tmp/file.some")

  assert result == Ok(list)
}
