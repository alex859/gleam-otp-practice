import gleam/set
import gleam/time/calendar.{April, Date}
import todo_list.{Entry}

pub fn adds_one_todo_test() {
  let list =
    todo_list.new() |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test"))

  let expected = [Entry(Date(2024, April, 1), "Test")]

  assert todo_list.entries(list, Date(2024, April, 1)) == expected
}

pub fn adds_more_todos_test() {
  let list =
    todo_list.new()
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test"))
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test 2"))

  let expected = [Entry(Date(2024, April, 1), "Test"), Entry(Date(2024, April, 1), "Test 2")]

  assert set.from_list(todo_list.entries(list, Date(2024, April, 1))) == set.from_list(expected)
}

pub fn gets_correct_todos_test() {
  let list =
    todo_list.new()
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test"))
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test 2"))
    |> todo_list.add_entry(Entry(Date(2025, April, 1), "Test 3"))

  let expected = [Entry(Date(2025, April, 1), "Test 3")]

  assert todo_list.entries(list, Date(2025, April, 1)) == expected
}
