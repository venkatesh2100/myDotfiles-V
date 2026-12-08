-- keybinds.lua
-- Converted from the user's Hyprland keybinds.conf.
-- Hyprland 0.55+ uses Lua configuration.

local mainMod = "SUPER"

local scrPath = os.getenv("HOME") .. "/myDotfiles-V/scripts"
local TERMINAL = "kitty"
local EDITOR = "code"
local EXPLORER = "dolphin"
local BROWSER = "firefox-official"

local function bind(keys, dispatcher, description, flags)
	flags = flags or {}
	if description then
		flags.description = description
	end
	hl.bind(keys, dispatcher, flags)
end

local function exec(keys, command, description, flags)
	bind(keys, hl.dsp.exec_cmd(command), description, flags)
end

-- Window Management

bind(mainMod .. " + Q", hl.dsp.window.close(), "Close focused window")
bind(mainMod .. " + DELETE", hl.dsp.exit(), "Kill Hyprland session")
exec(
	mainMod .. " + A",
	'rofi -show combi -combi-modes "drun,run" -show-icons -theme ~/.config/rofi/drun.rasi',
	"Application and command launcher"
)
exec(mainMod .. " + W", scrPath .. "/togglefloat.sh", "Toggle floating")
exec(
	mainMod .. " + V",
	[[sh -c 'cliphist list | wofi -theme ~/.config/wofi/style.css --dmenu | cliphist decode | wl-copy']],
	"Clipboard manager"
)

bind(mainMod .. " + G", hl.dsp.group.toggle(), "Toggle group")
bind("SHIFT + F11", hl.dsp.window.fullscreen(), "Toggle fullscreen")
bind("ALT + RETURN", hl.dsp.window.fullscreen(), "Toggle fullscreen")

exec(mainMod .. " + F1", [[hyprctl keyword monitor "eDP-1,disable"]], "Disable internal monitor")
exec(mainMod .. " + SHIFT + F1", [[hyprctl keyword monitor "eDP-1,preferred,auto,1"]], "Enable internal monitor")
exec(mainMod .. " + L", "hyprlock", "Lock screen")

exec(mainMod .. " + SHIFT + F", scrPath .. "/windowpin.sh", "Toggle pin on focused window")
exec(mainMod .. " + BACKSPACE", scrPath .. "/logout.sh", "Logout menu")

-- The original bind uses the right Alt and right Ctrl keys as modifiers.
exec("ALT_R + CONTROL_R", "killall waybar", "Toggle Waybar and reload config")

-- Focus

bind(mainMod .. " + LEFT", hl.dsp.focus({ direction = "l" }), "Focus left")
bind(mainMod .. " + RIGHT", hl.dsp.focus({ direction = "r" }), "Focus right")
bind(mainMod .. " + UP", hl.dsp.focus({ direction = "u" }), "Focus up")
bind(mainMod .. " + DOWN", hl.dsp.focus({ direction = "d" }), "Focus down")
bind("ALT + TAB", hl.dsp.window.cycle_next(), "Cycle focus")

-- Resize active window

bind(mainMod .. " + SHIFT + RIGHT", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), "Resize window right")
bind(mainMod .. " + SHIFT + LEFT", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), "Resize window left")
bind(mainMod .. " + SHIFT + UP", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), "Resize window up")
bind(mainMod .. " + SHIFT + DOWN", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), "Resize window down")

-- Move active window across the workspace.
-- The original checks whether the active window is floating; keep that behavior
-- in an external command rather than doing blocking work inside a Lua callback.
local moveActiveWindow =
	[[grep -q "true" <<< $(hyprctl activewindow -j | jq -r .floating) && hyprctl dispatch moveactive]]

exec(
	mainMod .. " + SHIFT + CONTROL + LEFT",
	moveActiveWindow .. [[ -30 0 || hyprctl dispatch movewindow l]],
	"Move active window left"
)
exec(
	mainMod .. " + SHIFT + CONTROL + RIGHT",
	moveActiveWindow .. [[ 30 0 || hyprctl dispatch movewindow r]],
	"Move active window right"
)
exec(
	mainMod .. " + SHIFT + CONTROL + UP",
	moveActiveWindow .. [[ 0 -30 || hyprctl dispatch movewindow u]],
	"Move active window up"
)
exec(
	mainMod .. " + SHIFT + CONTROL + DOWN",
	moveActiveWindow .. [[ 0 30 || hyprctl dispatch movewindow d]],
	"Move active window down"
)

-- exec(mainMod .. " + P", scrPath .. "/cycle_wall.sh", "Cycle wallpaper")

-- wl-gammarelay
exec(
	mainMod .. " + H",
	[[busctl --user call rs.wl-gammarelay / rs.wl.gammarelay UpdateTemperature n -- 100]],
	"Increase color temperature"
)
exec(
	mainMod .. " + N",
	[[busctl --user call rs.wl-gammarelay / rs.wl.gammarelay UpdateTemperature n -- -100]],
	"Decrease color temperature"
)

-- Mouse movement binds
bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), "Hold to move window", { mouse = true })
bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), "Hold to resize window", { mouse = true })
bind(mainMod .. " + Z", hl.dsp.window.drag(), "Hold to move window", { mouse = true })
bind(mainMod .. " + X", hl.dsp.window.resize(), "Hold to resize window", { mouse = true })

-- Launcher

exec(mainMod .. " + RETURN", TERMINAL, "Terminal emulator")
-- exec(mainMod .. " + E", EXPLORER, "File explorer")
exec(mainMod .. " + E", "dolphin", "File explorer")
exec(mainMod .. " + C", EDITOR, "Text editor")
exec(mainMod .. " + F", BROWSER, "Web browser")

-- Hardware controls: audio

exec("F5", scrPath .. "/volumecontrol.sh -o m", "Toggle mute output")
exec("XF86AudioMute", scrPath .. "/volumecontrol.sh -o m", "Toggle mute output")
exec("F6", scrPath .. "/volumecontrol.sh -o d", "Decrease volume")
exec("F7", scrPath .. "/volumecontrol.sh -o i", "Increase volume")
exec("XF86AudioMicMute", scrPath .. "/volumecontrol.sh -i m", "Toggle microphone mute")
exec("XF86AudioLowerVolume", scrPath .. "/volumecontrol.sh -o d", "Decrease volume")
exec("XF86AudioRaiseVolume", scrPath .. "/volumecontrol.sh -o i", "Increase volume")

-- Media

exec("XF86AudioPlay", "playerctl play-pause", "Play/pause media")
exec("XF86AudioPause", "playerctl play-pause", "Pause media")
exec("XF86AudioNext", "playerctl next", "Next media")
exec("XF86AudioPrev", "playerctl previous", "Previous media")

-- Brightness

exec("XF86MonBrightnessUp", scrPath .. "/brightnesscontrol.sh i", "Increase brightness")
exec("XF86MonBrightnessDown", scrPath .. "/brightnesscontrol.sh d", "Decrease brightness")

-- Utilities

exec(mainMod .. " + ALT + B", scrPath .. "/batterysaver.sh", "Game mode")
exec(mainMod .. " + P", scrPath .. "/wallpaper.sh", "Wall mode")

-- Screen capture

local regionScreenshot = [[
revts=$((9999999999 - $(date +%s))) &&
grim -g "$(slurp)" - | wl-copy &&
wl-paste > ~/Pictures/Screenshots/Screenshot-$revts.png &&
notify-send "Screenshot taken" "Region screenshot saved!" -t 2000
]]

local fullScreenshot = [[
revts=$((9999999999 - $(date +%s))) &&
grim - | wl-copy &&
wl-paste > ~/Pictures/Screenshots/Screenshot-$revts.png &&
notify-send "Screenshot taken" "Region screenshot saved!" -t 2000
]]

exec("PRINT", "bash -c " .. "'" .. regionScreenshot .. "'", "Capture selected region")
exec("SHIFT + PRINT", "bash -c " .. "'" .. fullScreenshot .. "'", "Capture whole screen")

-- Workspaces

for i = 1, 9 do
	bind(mainMod .. " + " .. tostring(i), hl.dsp.focus({ workspace = i }), "Navigate to workspace " .. i)
end

bind(mainMod .. " + 0", hl.dsp.focus({ workspace = 10 }), "Navigate to workspace 10")

bind(mainMod .. " + CONTROL + RIGHT", hl.dsp.focus({ workspace = "r+1" }), "Change active workspace forwards")
bind(mainMod .. " + CONTROL + LEFT", hl.dsp.focus({ workspace = "r-1" }), "Change active workspace backwards")
bind(mainMod .. " + CONTROL + DOWN", hl.dsp.focus({ workspace = "empty" }), "Navigate to nearest empty workspace")

-- Move focused window to a workspace

for i = 1, 9 do
	bind(mainMod .. " + SHIFT + " .. tostring(i), hl.dsp.window.move({ workspace = i }), "Move to workspace " .. i)
end

bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }), "Move to workspace 10")

-- Move focused window to a relative workspace
bind(
	mainMod .. " + CONTROL + ALT + RIGHT",
	hl.dsp.window.move({ workspace = "r+1" }),
	"Move window to next relative workspace"
)

-- NOTE: The original line was:
--   bindd = $mainMod Control+z, Left, ...
-- This looks like a typo for the preceding CONTROL+ALT + RIGHT/LEFT pair.
-- It has therefore been converted as CONTROL+ALT+LEFT.
bind(
	mainMod .. " + CONTROL + ALT + LEFT",
	hl.dsp.window.move({ workspace = "r-1" }),
	"Move window to previous relative workspace"
)

-- Scroll through existing workspaces

bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")

-- Special workspace / scratchpad

bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special" }), "Move to scratchpad")
bind(mainMod .. " + ALT + S", hl.dsp.window.move({ workspace = "special" }), "Move to scratchpad (silent)")
bind(mainMod .. " + S", hl.dsp.workspace.toggle_special(), "Toggle scratchpad")

-- Move focused window silently

for i = 1, 9 do
	bind(
		mainMod .. " + ALT + " .. tostring(i),
		hl.dsp.window.move({ workspace = i, follow = false }),
		"Move to workspace " .. i .. " (silent)"
	)
end

bind(mainMod .. " + ALT + 0", hl.dsp.window.move({ workspace = 10, follow = false }), "Move to workspace 10 (silent)")
