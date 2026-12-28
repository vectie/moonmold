# MoonMold Agent Guide

## Role

Work on governed spatial intent, editable digital models, representation
lineage, semantic adapter operations, and validation evidence.

## Working style

- Establish the user goal, constraints, and success criteria before choosing an implementation. Resolve routine choices from the existing context.
- Fix causes directly and preserve behavior that existing callers rely on.
- Read `docs/project/HANDOFF.md` when present and record newly discovered pitfalls there.
- Consider startup, rendering, and interaction costs where they affect the result. Complete the checks required for the change, and broaden them when failures or uncertainties warrant it.

## UI/UX

- Give every visible element a purpose. Keep labels, next actions, and recovery steps discoverable, and disclose secondary details where they are needed.
- Preserve the existing interface language. Follow shared MoonVis icon guidance and use local styles, familiar controls, and meaningful accessible names.
- Localize system labels while preserving filenames, identifiers, paths, and user-authored content.
- Distinguish empty, loading, and error states. Verify the affected interactions and layouts where users will encounter them. Test a packaged build when changing its packaging.

## MoonMold interface guidance

- Use `moonvis/docs/ICON_LANGUAGE.md` and compare MoonTown controls and MoonDesk's
  `ui/rabbita-desk/styles/type-hierarchy.css` for typography, control heights,
  spacing, corners, and row alignment.
- Keep copied assets local and exchange portable contracts with sibling products.

## Required boundaries

- Keep source, tests, fixtures, generated state, and evidence under
  `/Users/kq/moonsuite`.
- Use the MoonBit agent guide for MoonBit changes.
- Preserve exact semantic operation schemas. Do not add arbitrary Python,
  script, shell, eval, expression, URL, or physical-device surfaces.
- Treat presentation, simulation, and manufacturing outputs as derived
  siblings. They cannot silently replace engineering geometry.
- Do not label mock evidence as Blender evidence.
- A manufacturing candidate is analysis data, never fabrication authority.
- Do not depend on sibling source repositories. Exchange portable serialized
  contracts through versioned integration points.

## Validation

Run:

```sh
moon fmt
moon info --target native
moon check --target native --warn-list +unnecessary_annotation
moon test --target native --release --strip
```

Run both demo fixtures when changing operation compilation, representation
policy, canonicalization, or experiment reporting. Follow the
[native package check](docs/project/NATIVE_WORKBENCH.md#build-and-verify)
for both fixtures. Keep the workbench, adapters and test programs on
native MoonBit. Do not reintroduce a browser script or Node runtime.

