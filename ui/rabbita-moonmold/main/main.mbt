///|
priv struct AppModel(Model)

///|
impl Eq for AppModel with fn equal(_, _) {
  false
}

///|
fn main {
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=emit => (AppModel(initial_model()), status_request(emit)),
      update=(model, message, emit) => {
        let (command, next) = update(emit, message, model.0)
        (AppModel(next), command)
      },
    )
    model.map(model => view(emit, model.0))
  }).mount("app")
}
