# Unbroken Frontier — Windows build and verification runner

This public repository contains **build automation and export configuration only**. The game source remains in the private repository `Love-DC/Unbroken-Frontier` and is checked out at build time using a read-only Actions secret. No game source or access token is stored in this repository.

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

The Windows job checks that the secret exists without printing it. All jobs use it only to check out the private source; `persist-credentials` is disabled after checkout. The token is never written into the workflow, build artifact, or repository.

## Build and verify

1. Open the [Actions tab](https://github.com/Love-DC/CI/actions).
2. Select **Build Unbroken Frontier (Windows x64)**.
3. Select **Run workflow**.
4. Set `source_ref` to the same branch, tag, or commit in the private source repository for all jobs (default: `main`).
5. Wait for all three jobs to succeed.
6. Download the `Unbroken-Frontier-win64-<run id>` artifact.

The workflow runs three jobs in parallel against the **same checked-out source commit**:

### Windows x64 build

- Installs Godot 4.7.2 and the matching Windows export templates.
- Imports the project and exports a self-contained Windows x86_64 executable with the PCK embedded.
- Verifies the executable's PE header and x86_64 machine type.
- Launches the exported executable in headless mode as a startup smoke test.
- Uploads the playable ZIP and build logs.

### Gameplay, ecology and persistence regression

- Chronological grazing and page-backed history archive round-trips.
- Full fauna ecology, fresh-process persistence and legacy migration.
- Official world scene, visible wildlife and fog-memory screenshots.
- Plant, tree, persistence, world-streaming, simulation-clock and exploration regressions.
- Real main-menu entry, construction, workshop production, plank storage and a second-process save/load.

### HUD, readability and time controls

- Bilingual readability and full HUD regression.
- 1x/2x/3x simulation speed behavior.
- Actual GUI interactions at 1280x720 and 900x600, with screenshots.

The Windows ZIP contains:

- `Unbroken-Frontier.exe` — Windows x86_64 executable with the PCK embedded.
- `BUILD_INFO.json` — exact source ref and commit, Godot version, PE architecture validation, and startup-smoke result.
- `README.md` — player-facing startup and control notes.

The two regression jobs upload their own logs, reports and screenshots, including on failure. The artifact names include the GitHub Actions run ID, so the build and evidence can be matched.

## Validation boundary

A successful workflow means the selected source commit passed the included CI checks and produced a Windows executable that starts in headless mode. It is still necessary to launch the ZIP on a normal Windows desktop and inspect the actual interactive experience before treating it as a public release.

The executable is not code-signed. Windows SmartScreen may show an unknown-publisher warning.
