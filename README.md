# Unbroken Frontier — Windows build runner

This public repository contains **build automation only**. The game source remains in the private repository `Love-DC/Unbroken-Frontier` and is checked out at build time using a read-only Actions secret. No game source or access token is stored in this repository.

## One-time setup

Create a fine-grained personal access token for the private source repository:

1. Open [Fine-grained personal access tokens](https://github.com/settings/personal-access-tokens/new).
2. Set the resource owner to `Love-DC`.
3. Select **Only select repositories** and choose `Unbroken-Frontier`.
4. Grant **Contents: Read-only**. Keep Metadata at its default read-only permission.
5. Generate the token.

Add it to this repository as an Actions secret:

- Open [CI Actions secrets](https://github.com/Love-DC/CI/settings/secrets/actions/new).
- Secret name: `UF_SOURCE_TOKEN`.
- Secret value: the generated token.

The workflow checks that the secret exists without printing it. It uses the token only for checkout and disables persisted Git credentials after checkout.

## Build

1. Open the [Actions tab](https://github.com/Love-DC/CI/actions).
2. Select **Build Unbroken Frontier (Windows x64)**.
3. Select **Run workflow**.
4. Set `source_ref` to a branch, tag, or commit in the private source repository (default: `main`).
5. Download the `Unbroken-Frontier-win64-<run id>` artifact after the run succeeds.

The ZIP contains:

- `Unbroken-Frontier.exe` — Windows x86_64 executable with the PCK embedded.
- `BUILD_INFO.json` — exact source commit, Godot version, PE architecture validation, and startup-smoke result.
- `README.md` — player-facing startup notes.

Build logs are uploaded separately, including on failure.

## Validation boundary

The workflow installs Godot 4.7.2 and its Windows export templates, imports the project, exports the Windows x86_64 executable, verifies its PE machine type, and starts the exported program in headless mode.

A successful build is **not** a substitute for final interactive acceptance on a normal desktop. The separately maintained Godot regression workflows provide gameplay, GUI, and save/load evidence for their own exact source commit. Always compare `BUILD_INFO.json` with that tested commit before treating a build as a release candidate.

The executable is not code-signed. Windows SmartScreen may show an unknown-publisher warning.
