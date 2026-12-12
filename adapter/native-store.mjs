import { createHash } from 'node:crypto';
import { lstat, realpath, mkdir, readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { canonicalJson, assertWorkspaceRoot, requireSupportedPath } from './protocol.mjs';
import { reject } from './native-contract.mjs';
export const hash = bytes => `sha256:${createHash('sha256').update(bytes).digest('hex')}`;
export async function scoped(root, ref) {
  requireSupportedPath(ref);
  assertWorkspaceRoot(root);
  if (await realpath(root) !== root || typeof ref !== 'string' || !ref || path.isAbsolute(ref) || ref.includes('\\') || ref.includes('\0') || ref.split('/').some(x => ['', '.', '..'].includes(x))) reject('workspace-boundary','canonical relative path required');
  let cursor = root;
  for (const part of ref.split('/')) {
    cursor = path.join(cursor,part);
    try { if ((await lstat(cursor)).isSymbolicLink()) reject('workspace-boundary','symlinks are not accepted'); }
    catch (e) { if (e.code !== 'ENOENT') throw e; }
  }
  return cursor;
}
export const bytesAt = async (w,r) => readFile(await scoped(w,r));
export const jsonAt = async (w,r) => JSON.parse(await bytesAt(w,r));
export async function maybeJson(w,r) { try { return await jsonAt(w,r); } catch(e) { if(e.code === 'ENOENT') return null; throw e; } }
export async function immutable(w,r,value, exclusive = false) {
  const file = await scoped(w,r); await mkdir(path.dirname(file),{recursive:true});
  const bytes = `${canonicalJson(value)}\n`;
  try { await writeFile(file,bytes,{flag:'wx'}); }
  catch(e) { if (e.code !== 'EEXIST') throw e; if (exclusive || (await bytesAt(w,r)).toString() !== bytes) reject('immutable-output-conflict',r); }
  return bytes;
}
export async function artifactDigest(w,refs) {
  const ids=[]; for(const r of refs) ids.push(`${r}|${hash(await bytesAt(w,r))}`); return hash(ids.join('\n'));
}
