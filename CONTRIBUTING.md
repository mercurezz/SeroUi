# Contributing

Thanks for taking the time to improve SeroUi.

## Before you start

- Open an issue before large changes, new components, or API changes.
- Keep the library client-side only and free of game-specific behavior.
- Do not add exploit, cheat, or anti-cheat bypass code.
- Keep `SeroUi.lua` a single file with no external dependencies.

## Development

1. Fork the repository and create a branch.
2. Edit `SeroUi.lua`.
3. Test in Roblox Studio or an executor with `examples/Example.client.lua`.
4. Format with [StyLua](https://github.com/JohnnyMorganz/StyLua):

```bash
stylua SeroUi.lua examples
```

5. Update the relevant files in `docs/` if behavior or the API changed.
6. Add an entry under `Unreleased` in `CHANGELOG.md`.

## Style

- Tabs for indentation, double quotes, one statement per line.
- Public methods use `PascalCase`; internal fields use `_camelCase`.
- Keep components self-contained: they receive `ctx, parent, config`.
- Prefer `UDim2.fromOffset` for fixed control dimensions.
- Register global input connections through `ctx.connect` so `Window:Destroy()` can clean them up.
- Call user callbacks with `task.spawn` so an error cannot break the interface.

## Pull requests

- Describe what changed and why.
- Include before/after screenshots for visual changes.
- List the Roblox Studio version used for testing.
- Link the issue the PR resolves, if any.

By contributing, you agree that your work is licensed under the MIT License.
