///|
using @host {type V, v, prop, invoke, obj, merge}

///|
let api_bindings : V = obj([])

///|
fn execute_flow(arg_0 : V) -> V {
  let group_77 : V = arg_0
  let workspace : V = prop(group_77, "workspace")
  let request_ref : V = prop(group_77, "requestRef")
  let result_ref : V = prop(group_77, "resultRef")
  let draft_ref : V = prop(group_77, "draftRef")
  return invoke(prop(prop(api_bindings, "dependency_0"), "nativeFlow"), [
    obj([
      ("workspace", workspace),
      ("requestRef", request_ref),
      ("resultRef", result_ref),
      ("draftRef", draft_ref),
    ]),
  ])
}

///|
fn attest_flow(arg_0 : V) -> V {
  let group_226 : V = arg_0
  let workspace : V = prop(group_226, "workspace")
  let request_ref : V = prop(group_226, "requestRef")
  let result_ref : V = prop(group_226, "resultRef")
  let draft_ref : V = prop(group_226, "draftRef")
  let attestation_ref : V = prop(group_226, "attestationRef")
  let attestor_id : V = prop(group_226, "attestorId")
  let final_ref : V = prop(group_226, "finalRef")
  return invoke(prop(prop(api_bindings, "dependency_0"), "nativeFlow"), [
    obj([
      ("workspace", workspace),
      ("requestRef", request_ref),
      ("resultRef", result_ref),
      ("draftRef", draft_ref),
      ("attestationRef", attestation_ref),
      ("attestorId", attestor_id),
      ("finalRef", final_ref),
      ("attest", v(true)),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("executeFlow", v(execute_flow)), ("attestFlow", v(attest_flow))])
}
