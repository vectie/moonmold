import { nativeFlow } from "./native-flow.mjs";

export function executeFlow({ workspace, requestRef, resultRef, draftRef }) {
  return nativeFlow({ workspace, requestRef, resultRef, draftRef });
}

export function attestFlow({ workspace, requestRef, resultRef, draftRef, attestationRef, attestorId, finalRef }) {
  return nativeFlow({ workspace, requestRef, resultRef, draftRef, attestationRef, attestorId, finalRef, attest: true });
}
