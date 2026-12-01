<div align="center">

<a href="https://alt-tab.app/"><img src="docs/readme/main.svg" alt="AltTab — Find the right window. Keep your flow. See every window, even within the same app. Pick up where you left off. Download free for Mac." width="900"/></a>

<a href="https://jb.gg/OpenSource"><img src="docs/readme/sponsor.svg" alt="Supported by JetBrains" width="900"/></a>

</div>

## Community build

This branch enables all window-switching features locally, including search, extra shortcuts,
additional styles, and Auto Size. It does not use the official auto-updater. Build updates
from this branch with Xcode.

```sh
bash scripts/build_fork.sh
bash scripts/install_fork.sh DerivedData/Build/Products/Release/AltTab.app
```

The installer replaces `/Applications/AltTab.app` and backs up the old app and preferences to
`~/Library/Application Support/AltTab Fork/Backups/`. The fork uses the same preferences domain.
macOS may ask you to grant Accessibility and Screen Recording again because the signature changes.
Set `ALT_TAB_CODE_SIGN_IDENTITY` before building to sign with an identity from your keychain.
