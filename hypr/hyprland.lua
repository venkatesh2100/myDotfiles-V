-- Hyprland Lua configuration migrated from hyprland.conf.
-- Requires Hyprland 0.55+ (Lua configuration).
--
-- External files from the old config also need to be migrated:
--   ~/.config/hypr/keybinds.conf   -> keybinds.lua
--   ~/.config/hypr/macchiato.conf  -> macchiato.lua
-- The modules are required below.

-- Theme module. The converted macchiato.lua should return a table containing:
--   mantleAlpha, surface1, overlay1, baseAlpha
local theme = require("macchiato")

-- External keybindings module. Convert keybinds.conf to keybinds.lua first.
require("keybinds")

----------------
-- STARTUP
----------------
hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd --all")
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("/usr/libexec/xdg-desktop-portal -r &")
	hl.exec_cmd("wl-paste --watch cliphist store")
	hl.exec_cmd("$HOME/myDotfiles-V/scripts/wallpaper.sh restore")
	hl.exec_cmd("wl-gammarelay")
	hl.exec_cmd("waybar &")
	hl.exec_cmd("hypridle &")
	hl.exec_cmd("dunst -config $HOME/.config/dunst/dunstrc")
end)

----------------
-- MONITORS
----------------
hl.monitor({
	output = "eDP-1",
	mode = "preferred",
	position = "auto",
	scale = 1.25,
	transform = 0,
})

hl.monitor({
	output = "HDMI-A-1",
	mode = "1920x1080@60",
	position = "auto-up",
	scale = 1.25,
	transform = 0,
})

-- Original commented alternative:
-- hl.monitor({
--     output = "HDMI-A-1",
--     mode = "1080x1920@180",
--     position = "1536x0",
--     scale = 1,
--     transform = 1,
-- })

----------------
-- ENVIRONMENT
----------------
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("LIBVA_DRIVER_NAME", "iHD")
hl.env("VDPAU_DRIVER", "va_gl")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "mesa")
hl.env("MOZ_WEBRENDER", "1")
hl.env("MOZ_ACCELERATED", "1")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("KDE_FULL_SESSION", "true")
hl.env("KDE_SESSION_VERSION", "6")

----------------
-- CURSOR
----------------
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")

----------------
-- INPUT
----------------
hl.config({
	input = {
		kb_layout = "us",
		repeat_rate = 35,
		repeat_delay = 250,
		accel_profile = "adaptive",
		follow_mouse = 1,
		sensitivity = 0,
		touchpad = {
			natural_scroll = false,
			tap_and_drag = true,
			scroll_factor = 0.85,
			drag_lock = true,
		},
	},
})

----------------
-- XWAYLAND
----------------
hl.config({
	xwayland = {
		force_zero_scaling = true,
	},
})

----------------
-- GENERAL
----------------
hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 8,
		border_size = 1,
		col = {
			inactive_border = theme.mantleAlpha,
			active_border = theme.surface1,
		},
		layout = "dwindle",
	},
})

----------------
-- DECORATION
----------------
hl.config({
	decoration = {
		rounding = 10,
		blur = {
			enabled = true,
			new_optimizations = true,
		},
		shadow = {
			enabled = true,
			range = 4,
			render_power = 4,
			offset = { 0, 0 },
			color = theme.overlay1,
			color_inactive = "0xff" .. theme.baseAlpha,
		},
	},
})

----------------
-- ANIMATIONS
----------------
hl.config({ animations = { enabled = true } })

hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("md3_standard", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })
hl.curve("md3_decel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("md3_accel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.1 } } })
hl.curve("crazyshot", { type = "bezier", points = { { 0.1, 1.5 }, { 0.76, 0.92 } } })
hl.curve("hyprnostretch", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
hl.curve("menu_decel", { type = "bezier", points = { { 0.1, 1 }, { 0, 1 } } })
hl.curve("menu_accel", { type = "bezier", points = { { 0.38, 0.04 }, { 1, 0.07 } } })
hl.curve("easeInOutCirc", { type = "bezier", points = { { 0.85, 0 }, { 0.15, 1 } } })
hl.curve("easeOutCirc", { type = "bezier", points = { { 0, 0.55 }, { 0.45, 1 } } })
hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("softAcDecel", { type = "bezier", points = { { 0.26, 0.26 }, { 0.15, 1 } } })
hl.curve("md2", { type = "bezier", points = { { 0.4, 0 }, { 0.2, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "md3_accel", style = "popin 60%" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "md3_decel" })
hl.animation({ leaf = "layers", enabled = true, speed = 2, bezier = "md3_decel", style = "slide" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 3, bezier = "menu_decel", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.6, bezier = "menu_accel" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 2, bezier = "menu_decel" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 4.5, bezier = "menu_accel" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 7, bezier = "menu_decel", style = "slide" })
-- The original config contains three workspaces rules; Hyprland uses the last
-- matching animation setting, so these are kept in the same order.
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "softAcDecel", style = "slide" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 7, bezier = "menu_decel", style = "slidefade 15%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "md3_decel", style = "slidefadevert 15%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "md3_decel", style = "slidevert" })

----------------
-- LAYOUTS
----------------
hl.config({
	dwindle = {
		preserve_split = true,
		default_split_ratio = 1.2,
		smart_resizing = true,
	},
	master = {
		new_status = "master",
	},
})

----------------
-- GESTURES
----------------
-- workspace_swipe was commented out in the original config, so no gesture
-- configuration is emitted here.

----------------
-- MISC
----------------
hl.config({
	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		key_press_enables_dpms = true,
		mouse_move_enables_dpms = true,
		animate_manual_resizes = true,
		enable_swallow = false,
		focus_on_activate = true,
		vrr = 2,
	},
})

----------------
-- BINDS
----------------
hl.config({
	binds = {
		workspace_back_and_forth = true,
	},
})

----------------
-- PER-DEVICE CONFIG
----------------
hl.device({
	name = "epic mouse V1",
	sensitivity = -0.5,
})

----------------
-- WINDOW RULES
----------------
hl.window_rule({
	match = { class = "^(org\\.mozilla\\.firefox)$" },
	opacity = "0.95 0.95",
})

hl.window_rule({
	match = { class = "^(org\\.kde\\.dolphin)$" },
	opacity = "0.9 0.9",
})

hl.window_rule({
	match = { title = "^(mpv)$" },
	float = true,
	size = { "95%", "75%" },
	opacity = "1.0 override",
})

hl.window_rule({
	match = { title = ".*imv.*" },
	float = true,
	size = { "70%", "70%" },
	opacity = "1.0 override",
})

hl.window_rule({
	match = { title = ".*\\.pdf$" },
	float = true,
	maximize = true,
	opacity = "1.0 override",
})

hl.window_rule({
	match = { title = ".*YouTube - Brave$" },
	opacity = "1.0 override",
})

hl.window_rule({
	match = { class = "^(org\\.telegram\\.desktop)$" },
	opacity = "1.0 override",
})

hl.window_rule({
	match = { title = "^(swappy)$" },
	opacity = "1.0 override",
	center = true,
	stay_focused = true,
})

hl.window_rule({
	match = { title = "^(.*Network Manager.*)$" },
	float = true,
})

-- End of migrated hyprland.lua
