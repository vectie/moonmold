///|
fn main raise {
  let args = @env.args()
  if args is [_, "version"] {
    println(@batch.PROTOCOL)
    return
  }
  guard args is [_, command, input, output] else {
    fail(
      "usage: moonmold-native-cad version | batch REQUEST OUTPUT_DIR | verify REQUEST OUTPUT_DIR | recipe INPUT OUTPUT.3mf",
    )
  }
  match command {
    "batch" => @batch.build(input, output)
    "verify" => @batch.verify(input, output)
    "recipe" => @batch.render_recipe(input, output)
    _ => fail("unsupported native CAD operation")
  }
}
