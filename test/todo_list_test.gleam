import gleam/time/calendar.{April, Date}
import todo_list

pub fn adds_one_todo_test() {
  let list =
    todo_list.new() |> todo_list.add_entry(#(Date(2024, April, 1), "Test"))

  let expected = ["Test"]

  assert todo_list.get(list, Date(2024, April, 1)) == expected
}

pub fn adds_more_todos_test() {
  let list =
    todo_list.new()
    |> todo_list.add_entry(#(Date(2024, April, 1), "Test"))
    |> todo_list.add_entry(#(Date(2024, April, 1), "Test 2"))

  let expected = ["Test 2", "Test"]

  assert todo_list.get(list, Date(2024, April, 1)) == expected
}

pub fn gets_correct_todos_test() {
  let list =
    todo_list.new()
    |> todo_list.add_entry(#(Date(2024, April, 1), "Test"))
    |> todo_list.add_entry(#(Date(2024, April, 1), "Test 2"))
    |> todo_list.add_entry(#(Date(2025, April, 1), "Test 3"))

  let expected = ["Test 3"]

  assert todo_list.get(list, Date(2025, April, 1)) == expected
}
