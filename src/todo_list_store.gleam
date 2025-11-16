import gleam/result
import simplifile.{type FileError}
import todo_list.{type TodoList}

pub fn save(list: TodoList, filename: String) {
  let bits = list |> to_binary

  case simplifile.write_bits(filename, bits:) {
    Error(a) -> {
      echo a
      Nil
    }
    Ok(_) -> Nil
  }
}

pub fn read(filename: String) -> Result(TodoList, FileError) {
  filename
  |> simplifile.read_bits
  |> result.map(fn(bits) { to_dynamic(bits) })
}

@external(erlang, "erlang", "term_to_binary")
fn to_binary(message: a) -> BitArray

@external(erlang, "erlang", "binary_to_term")
fn to_dynamic(bytes: BitArray) -> TodoList
