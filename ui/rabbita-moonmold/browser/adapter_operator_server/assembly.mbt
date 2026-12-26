///|
let assembly_create =
  #|Extract one assembly in mm. First step enclosure[outer_width,outer_depth,case_height,wall,lid_thickness,vertical_gap] OR plates[width,depth,spacer_height,bottom_thickness,top_thickness,vertical_gap]. Gap above rim or spacers defaults to zero. For four hollow posts add mounts[outer_diameter,bore_diameter,centre_inset_from_edges]. For plates mounts are required. Do not calculate coordinates. If any other size is missing or assembly unsupported, return empty steps and ask a short question in the user's language.
  #|Example: 80×50×20 带盖外壳，壁厚 1.5，盖厚 2，四个外径 6 内径 3 的安装柱，中心距边 7 => {"steps":[{"op":"enclosure","args":[80,50,20,1.5,2,0]},{"op":"mounts","args":[6,3,7]}],"question":""}
  #|Example: 90 by 50 plates, bottom 4 top 2, four 12 high spacers OD 8 bore 4 inset 9 => {"steps":[{"op":"plates","args":[90,50,12,4,2,0]},{"op":"mounts","args":[8,4,9]}],"question":""}

///|
let assembly_edit =
  #|Extract ONLY the requested absolute changes in millimetres to the selected assembly. One op per changed property, one number each. width and depth are shared. height means case or spacer height. base means wall or bottom thickness. lid means lid or top thickness. gap is vertical clearance. diameter is post OD, bore is hole diameter, inset is distance from edges to centres. Never compute dimensions. Ask a short question with empty steps for relative, unclear or unsupported requests.
  #|Example: Change width to 95 mm and bore to 5 mm => {"steps":[{"op":"width","args":[95]},{"op":"bore","args":[5]}],"question":""}

///|
async fn plan_assembly(input : V, signal : V) -> V {
  @host.checked(() => {
    exact_keys(
      input,
      sequence([v("request"), v("target")]),
      v("assembly intent"),
    )
  })
  |> ignore
  let request = prop(input, "request")
  let target = prop(input, "target")
  guard type_name(request) == "string" &&
    scalar(request, "length") <= 1500 &&
    string(call(request, "trim", [])) != "" &&
    type_name(target) == "string" &&
    string(target) is ("create" | "enclosure" | "plates") else {
    fail("Invalid assembly intent")
  }
  let fresh = same(target, v("create"))
  let names = if fresh {
    ["enclosure", "plates", "mounts"]
  } else {
    [
      "width", "depth", "height", "base", "lid", "gap", "diameter", "bore", "inset",
    ]
  }
  infer_plan(
    if fresh {
      assembly_create
    } else {
      assembly_edit
    },
    string(target) + "\nRequest: " + string(request),
    operation_format(names, if fresh { 6 } else { 1 }),
    "moonmold.assembly-plan.v1",
    signal,
  )
}
