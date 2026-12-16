# mpv-helpers

![Lua](https://img.shields.io/badge/Lua-2C2D72?style=flat&logo=lua&logoColor=white)
![MPV](https://img.shields.io/badge/MPV-703e79?style=flat&logo=data:image/svg+xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4KPCEtLSBMaWNlbnNlOiBBcGFjaGUuIE1hZGUgYnkgbGF3bmNoYWlybGF1bmNoZXI6IGh0dHBzOi8vZ2l0aHViLmNvbS9sYXduY2hhaXJsYXVuY2hlci9sYXduaWNvbnMgLS0+Cjxzdmcgd2lkdGg9IjgwMHB4IiBoZWlnaHQ9IjgwMHB4IiB2aWV3Qm94PSIwIDAgMTkyIDE5MiIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB4bWw6c3BhY2U9InByZXNlcnZlIiBpZD0iTGF5ZXJfMSIgeD0iMCIgeT0iMCIgc3R5bGU9ImVuYWJsZS1iYWNrZ3JvdW5kOm5ldyAwIDAgMTkyIDE5MiIgdmVyc2lvbj0iMS4xIj48c3R5bGU+LnN0MCwuc3Qxe2ZpbGw6bm9uZTtzdHJva2U6IzAwMDAwMDtzdHJva2Utd2lkdGg6MTI7c3Ryb2tlLW1pdGVybGltaXQ6MTB9LnN0MXtzdHJva2Utd2lkdGg6Nn08L3N0eWxlPjxjaXJjbGUgY3g9Ijk2IiBjeT0iOTYiIHI9Ijc0IiBjbGFzcz0ic3QwIi8+PHBhdGggZD0iTTExMi44IDk0LjEgODUuNSA3OC40Yy0xLjQtLjktMy40LjItMy40IDEuOXYzMS41YzAgMS42IDEuOSAyLjggMy40IDEuOUwxMTIuNyA5OGMxLjUtMSAxLjUtMy4xLjEtMy45eiIgY2xhc3M9InN0MCIvPjxjaXJjbGUgY3g9Ijk2IiBjeT0iOTYiIHI9IjM5IiBjbGFzcz0ic3QxIi8+PGNpcmNsZSBjeD0iOTgiIGN5PSI5Mi40IiByPSI1Mi41IiBjbGFzcz0ic3QxIi8+PC9zdmc+)

Collection of Lua helpers I use in my MPV scripts.

## Setup & Integration

### For Plugin Developers (Git Submodule)

Link `mpv-helpers` directly inside your plugin repository:

1. Add `mpv-helpers` as a submodule in your plugin's root directory:
   ```bash
   git submodule add https://github.com/ExiledEye/mpv-helpers.git mpv-helpers
   ```
2. Add the submodule path (and `~~/script-modules/` as a fallback) to `package.path` at the top of your `main.lua`:
   ```lua
   local utils = require("mp.utils")
   local script_dir = mp.get_script_directory()

   local extra_paths = {}
   if script_dir then
       table.insert(extra_paths, utils.join_path(utils.join_path(script_dir, "mpv-helpers"), "?.lua"))
   end
   table.insert(extra_paths, utils.join_path(mp.command_native({"expand-path", "~~/script-modules"}), "?.lua"))
   table.insert(extra_paths, package.path)
   package.path = table.concat(extra_paths, ";")
   ```
3. Require any helper module in your script:
   ```lua
   local confhelper = require("confhelper")
   local loghelper = require("loghelper")
   ```

> **Notes:**
> * Remind your users to clone with `git clone --recursive <your-plugin-url>` (or run `git submodule update --init`).
> * To pull the latest helper updates into a plugin, run `git submodule update --remote --merge`.

### For End Users / Shared Installation (`script-modules`)

If a plugin does not bundle `mpv-helpers` (or you downloaded a raw source ZIP), place the `.lua` files from this repository inside your MPV `script-modules` folder:
* **Windows**: `%APPDATA%\mpv\script-modules\` (or portable `mpv\script-modules\`)
* **Linux/macOS**: `~/.config/mpv/script-modules/`

---

## Modules

### `confhelper.lua`

Config file installer and loader helper.

#### What it does:
* Checks `~~/script-opts/` for `<script_name>.conf`.
* If missing, automatically copies the default template `<script_name>.conf` from your plugin folder (or `<plugin_dir>/script-opts/`) into `~~/script-opts/`, creating the directory if needed.
* Loads the configuration into your options table using `mp.options.read_options`.
* Includes cross-platform error handling for Windows, macOS, and Linux.

#### Usage:
1. Place `<your_script_name>.conf` in your plugin's root directory (or in `<your_plugin>/script-opts/`). This acts as the default template.
2. In your `main.lua`:
   ```lua
   local confhelper = require("confhelper")

   local options = {
       example_option1 = true,
       example_option2 = "default",
   }

   -- Returns the populated options table and the resolved path in script-opts
   local _, options_path = confhelper.run("your_script_name", options)
   ```
   Or if you don't need `options_path`:
   ```lua
   local options = confhelper.run("your_script_name", {
       example_option1 = true,
       example_option2 = "default",
   })
   ```

**Note**: You do not need to call `require("mp.options").read_options` manually—`confhelper.run()` handles it automatically.

---

### `loghelper.lua`

Conditional console and OSD logging helper.

#### What it does:
Provides lightweight wrappers around `mp.msg.info` and `mp.osd_message` gated by boolean flags (such as `options.verbose_infolog`, `options.verbose_debuglog`, and `options.verbose_osdlog`), keeping logging checks out of your main script logic.

#### Usage:
```lua
local loghelper = require("loghelper")

-- Console info log (only logs if first argument is true)
loghelper.consolelog_info(options.verbose_infolog, "Script initialized.")

-- Console debug log (only logs if first argument is true)
loghelper.consolelog_debug(options.verbose_debuglog, "Resolved path: " .. tostring(path))

-- On-screen display message (only shows if first argument is true; duration in seconds)
loghelper.osdlog(options.verbose_osdlog, "Title updated!", 2)
```

---

## Support

If you encounter any problems or have suggestions, please [open an issue](https://github.com/ExiledEye/mpv-helpers/issues).

## License

Copyright (c) 2026 Exiled Eye  
This project is licensed under the MPL-2.0 License.  
Refer to the [LICENSE](LICENSE) file for details.
