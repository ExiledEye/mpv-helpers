--[[
    This file is part of mpv-helpers
    https://github.com/ExiledEye/mpv-helpers

    confhelper.lua
    Author: Exiled Eye
    Version: 1.1
    Description: Config file installer and loader helper.

    Copyright (c) 2026 Exiled Eye
    Licensed under the MPL-2.0 License.
    Refer to the LICENSE file for details.
]]

local utils = require("mp.utils")
local M = {}

local function file_exists(path)
    local info = utils.file_info(path)
    return info ~= nil and info.is_file
end

local function ensure_dir(dir_path)
    local is_windows = package.config:sub(1, 1) == "\\"
    local args = is_windows
        and { "cmd", "/c", "mkdir", dir_path:gsub("/", "\\") }
        or { "mkdir", "-p", dir_path }

    mp.command_native({
        name = "subprocess",
        playback_only = false,
        capture_stdout = true,
        capture_stderr = true,
        args = args
    })
end

local function install_conf(script_name, base, dest_folder)
    if not base then
        mp.msg.error("Could not determine script directory for " .. script_name)
        return nil
    end

    local conf_name = script_name .. ".conf"
    local source = utils.join_path(base, conf_name)

    if not file_exists(source) then
        source = utils.join_path(utils.join_path(base, "script-opts"), conf_name)
        if not file_exists(source) then
            mp.msg.error("Could not find source config file in " .. base)
            return nil
        end
    end

    local dest_path = utils.join_path(dest_folder, conf_name)

    mp.msg.info("Conf file source: " .. source)
    mp.msg.info("Conf file target folder: " .. dest_folder)

    ensure_dir(dest_folder)

    local r = io.open(source, "rb")
    if not r then
        mp.msg.error("Conf file failed to open source: " .. source)
        return nil
    end

    local w = io.open(dest_path, "wb")
    if not w then
        r:close()
        mp.msg.error("Conf file failed to open destination: " .. dest_path)
        return nil
    end

    w:write(r:read("*a"))
    r:close()
    w:close()
    mp.msg.info("Conf file installed successfully to: " .. dest_path)
    return dest_path
end

function M.run(script_name, opts)
    opts = opts or {}
    local base = mp.get_script_directory()
    local mp_options = require("mp.options")

    local script_opts_dir = mp.command_native({"expand-path", "~~/script-opts"})
    local options_path = utils.join_path(script_opts_dir, script_name .. ".conf")

    if not file_exists(options_path) then
        mp.msg.error("Missing " .. script_name .. ".conf in script-opts directory")
        local installed_path = install_conf(script_name, base, script_opts_dir)
        if installed_path then
            mp_options.read_options(opts, script_name)
            mp.osd_message(script_name .. ".conf automatically installed. Configure the script and restart mpv.", 10)
        else
            mp.osd_message("Failed to install " .. script_name .. ".conf. Check console for more information.", 10)
            mp.msg.error("Failed to install " .. script_name .. ".conf. Consider installing it manually. Running with defaults for this session.")
        end
    else
        mp_options.read_options(opts, script_name)
    end

    return opts, options_path
end

return M