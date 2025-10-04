import gleam/erlang/process
import gleam/int
import gleam/io

pub fn main() -> Nil {
  let result = run_query()
  io.println(int.to_string(result))
  Nil
}

fn run_query() -> Int {
  process.sleep(2000)
  10
}
