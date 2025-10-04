import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/list

pub fn main() -> Nil {
  list.range(0, 5)
  |> list.map(run_query)
  |> list.each(fn(a) { io.println(int.to_string(a)) })
  Nil
}

fn run_query(a: Int) -> Int {
  process.sleep(2000)
  a
}
