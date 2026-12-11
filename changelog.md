# Changelog

## Unreleased (fork of hillyu/dwmac v0.2.1)

**Bug Fixes:**

*   **CPU spin:** dwmac no longer retries registering an app forever when macOS won't let it observe the app (for example an app that quit right after launching, or the Dock). This caused high CPU use in dwmac, launchd and logd, and hung CLI commands.
*   **Stack gaps:** inner gaps that don't fit in the stack are dropped instead of giving windows a negative size ([hillyu/dwmac#4](https://github.com/hillyu/dwmac/issues/4)).
*   **Config:** `default-mfact` outside 0.05–0.95 is now a config error instead of a negative master or stack size. A config file that can't be read is reported instead of being replaced by the defaults.
*   **Ported from AeroSpace:**
    *   A crash ("Value is already destroyed") when an app quits.
    *   Floating windows could get stuck in a screen corner.
    *   Clicking the menu bar switched workspace when "Displays have separate Spaces" is off.
    *   Focus jumped to the first window after a fullscreen window closed.
    *   A tiled window could be left out of the layout after a fast mouse drag.
    *   Menu bar style previews disappeared when built with the macOS 27 SDK.
    *   An over-release of the Accessibility prompt option.

**Fork:**

*   Bundle ID is now `io.github.enne-yuug.dwmac`. macOS treats it as a new app, so grant Accessibility again after updating.
*   Install from source with `./install-from-sources.sh`, which signs with `dwmac-codesign-certificate` when it exists. There is no Homebrew tap.
*   Docs are published to https://enne-yuug.github.io/dwmac/ and bugs go to GitHub Issues.
*   The menu bar no longer shows upstream's GitHub Sponsors button.
*   Restored AeroSpace's copyright notice in the license, which dwmac had replaced.

**Build & Maintenance:**

*   Builds with Swift 6.4 (Xcode 27) under warnings-as-errors.
*   `run-tests.sh` and `build-release.sh` pass on a clean checkout. The docs build works on Ruby 4.
*   Removed `node_modules`, which had been committed by accident.

## v0.2.1 and earlier

**Features & Enhancements:**

*   **"i3 style ordered with icons" Menu Bar Style:**
    *   Added a new menu bar style that displays workspace squares followed by icons of the applications running in that workspace.
    *   Icons are fetched dynamically using `NSWorkspace` and scaled for clarity on Retina displays.
    *   Configurable via Experimental UI Settings.

*   **Smart Floating Windows:**
    *   Fixed a bug where heuristic-detected floating windows (e.g., System Settings, Safari Preferences) were incorrectly initialized as tiling. This ensures that windows without a fullscreen button float automatically as intended.

*   **Refactor: "Tree" to "Node/Model":**
    *   Renamed "tree" related concepts to `Node`, `DwNode`, and `Model` to better reflect the non-strict tree architecture.
    *   Moved `Sources/AppBundle/tree` to `Sources/AppBundle/dwmodel`.
    *   Updated all internal references from `TreeNode`, `NilTreeNode`, etc., to their new counterparts.

*   **Master-Stack Layout Support:**
    *   Implemented the `master-stack` tiling layout (`h_master_stack` and `v_master_stack`).
    *   Added `move-node-to-master` command to move the focused window to the master area.
    *   Updated `layout` command to support switching to `master-stack`.
    *   Updated `layoutRecursive.swift` to handle rendering of the master-stack layout.
    *   Updated `TilingContainer` to include `masterStack` layout case and `mfact` property (default 0.5).

*   **`mfact` Command:**
    *   Introduced the `mfact` command to adjust the master area split ratio (similar to dwm/i3).
    *   Supports setting an absolute value (e.g., `mfact 0.6`) or relative adjustments (e.g., `mfact +0.05`, `mfact -0.05`).
    *   Added validation to ensure `mfact` stays within the 0.05 to 0.95 range.

*   **Command Improvements:**
    *   **Focus:** Verified master-stack focus behavior.
    *   **Resize:** Implemented fine-grained resize controls and consolidated logic.
    *   **Consistency:** Enforced consistent command naming for `dfs-next` and `dfs-prev`.

**Bug Fixes:**

*   **Config Overwrite:** Fixed a critical bug where `default-root-container-layout = 'master-stack'` specified in the config was being overwritten and ignored at startup in `initAppBundle.swift`.
*   **Argument Parsing:** Fixed an issue where negative numbers in `mfact` arguments were incorrectly treated as flags.

**Documentation:**

*   Added documentation for the new `mfact` command (`docs/dwmac-mfact.adoc`).
*   Added documentation for `move-node-to-master` command (`docs/dwmac-move-node-to-master.adoc`).
*   Updated `dwmac-layout.adoc` and `guide.adoc` to include the `master-stack` layout option.
*   Updated `default-config.toml` to list `master-stack` as a valid option for `default-root-container-layout`.

**Tests:**

*   Added unit tests for `MfactCommand`, `MoveNodeToMasterCommand`, and `LayoutCommand`.
*   Added `FocusCommandMasterStackTest` to verify focus navigation in master-stack layouts.
*   Added `DefaultLayoutTest` to verify the configuration of the default layout.

**Build & Maintenance:**

*   Updated `build-release.sh` (details not fully visible in summary, but likely related to build process adjustments).
*   Updated generated files (git hash, command help, subcommand descriptions).
*   Started rebranding efforts to "Dwmac" (referenced in commit `9f0c446c`).
