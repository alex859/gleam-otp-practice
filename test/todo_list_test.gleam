import gleam/set
import gleam/time/calendar.{April, Date, January}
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

  let expected = [
    Entry(Date(2024, April, 1), "Test"),
    Entry(Date(2024, April, 1), "Test 2"),
  ]

  assert set.from_list(todo_list.entries(list, Date(2024, April, 1)))
    == set.from_list(expected)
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

pub fn updates_todo_test() {
  let list =
    todo_list.new()
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test"))
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test 2"))

  let updated =
    list
    |> todo_list.update_entry(2, fn(current) {
      Entry(..current, date: Date(2026, January, 1))
    })

  let expected = [Entry(Date(2026, January, 1), "Test 2")]

  assert todo_list.entries(updated, Date(2026, January, 1)) == expected
}

pub fn does_not_change_if_id_missing_test() {
  let list =
    todo_list.new()
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test"))
    |> todo_list.add_entry(Entry(Date(2024, April, 1), "Test 2"))

  let updated =
    list
    |> todo_list.update_entry(5, fn(current) {
      Entry(..current, date: Date(2026, January, 1))
    })

  assert updated == list
}
