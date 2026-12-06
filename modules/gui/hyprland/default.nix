{
	...
}:
{
	services.hyprpolkitagent.enable = true;

	wayland.windowManager.hyprland = {
		enable = true;
		xwayland.enable = true;
		extraConfig = ''
			-- Managed by Home Manager. Hyprland >= 0.55 (Lua config).

			local colors = require("wallust")

			---- Variables ----
			local terminal    = "kitty"
			local fileManager = "thunar"
			local mainMod     = "SUPER"

			---- Monitors ----
			-- Fallback rule: any monitor without an explicit rule is placed to the right
			-- of the existing ones at its preferred mode. Plug in and go.
			hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
			hl.monitor({ output = "desc:Acer Technologies X27U X2 2524001483900", mode = "2560x1440@60", position = "auto-left", scale = 1 })
			-- hl.monitor({ output = "desc:Dell Inc. DELL U2723QE ABC1234", mode = "preferred", position = "auto-up", scale = 1 })

			---- Autostart ----
			hl.on("hyprland.start", function()
				hl.exec_cmd("noctalia")
				hl.exec_cmd("systemctl --user start hyprpolkitagent")
			end)

			---- Environment ----
			hl.env("XCURSOR_SIZE", "24")
			hl.env("HYPRCURSOR_SIZE", "24")

			---- Look and feel ----
			hl.config({
				general = {
					gaps_in     = 5,
					gaps_out    = 20,
					border_size = 4,
					col = {
						active_border   = { colors = { colors.color13, colors.color5 }, angle = 45 },
						inactive_border = "rgba(595959aa)",
					},
					resize_on_border = false,
					allow_tearing    = true,
					layout           = "dwindle",
				},

				decoration = {
					rounding         = 3,
					active_opacity   = 1.0,
					inactive_opacity = 1.0,

					blur = {
						enabled        = true,
						size           = 11,
						passes         = 3,
						xray           = false,
						ignore_opacity = true,
						noise          = 0.08,
						contrast       = 1.5,
						vibrancy       = 0.1696,
					},
				},

				dwindle = {
					preserve_split = true,
				},

				master = {
					new_status = "master",
				},

				misc = {
					force_default_wallpaper = 0,
					disable_hyprland_logo   = true,
					middle_click_paste      = false,
				},

				input = {
					kb_layout     = "us",
					follow_mouse  = 1,
					accel_profile = "flat",
					sensitivity   = 0,
					touchpad = {
						natural_scroll       = true,
						disable_while_typing = false,
					},
				},

				cursor = {
					-- no_hardware_cursors = 1,
				},

				gestures = {
					workspace_swipe_touch    = true,
					workspace_swipe_distance = 500,
				},
			})

			---- Animations ----
			hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.5 }, { 0.3, 1.05 } } })

			hl.animation({ leaf = "windows",     enabled = true, speed = 3, bezier = "myBezier" })
			hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3, bezier = "default", style = "popin 80%" })
			hl.animation({ leaf = "border",      enabled = true, speed = 5, bezier = "default" })
			hl.animation({ leaf = "borderangle", enabled = true, speed = 4, bezier = "default" })
			hl.animation({ leaf = "fade",        enabled = true, speed = 3, bezier = "default" })
			hl.animation({ leaf = "workspaces",  enabled = true, speed = 4, bezier = "default" })

			---- Touchpad gesture ----
			hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

			---- Per-monitor workspaces ----
			-- Every monitor owns its own block of WS_PER_MONITOR workspaces, and SUPER+1..5
			-- always means "the Nth workspace of the monitor I'm on".
			--
			-- Monitor "slot" 0 owns workspaces 1-5, slot 1 owns 6-10, slot 2 owns 11-15, ...
			-- Slots are keyed by output NAME so numbering doesn't shift when monitors are
			-- hot-plugged. List your outputs here for fixed numbering regardless of the order
			-- they get detected in (see `hyprctl monitors`); anything not listed gets the
			-- next free slot in the order it shows up.
			local WS_PER_MONITOR = 5
			local monitor_order  = { "eDP-1" }   -- e.g. { "eDP-1", "DP-1", "HDMI-A-1" }

			local slots      = {}
			local next_extra = #monitor_order
			for i, name in ipairs(monitor_order) do
				slots[name] = i - 1
			end

			local function slot_of(name)
				if slots[name] == nil then
					slots[name] = next_extra
					next_extra  = next_extra + 1
				end
				return slots[name]
			end

			local function ws_id(slot, n)
				return tostring(slot * WS_PER_MONITOR + n)
			end

			-- Bind this monitor's workspaces to it. Called for monitors already present at
			-- config load and again whenever one is plugged in.
			local function setup_monitor(monitor)
				local slot = slot_of(monitor.name)
				for n = 1, WS_PER_MONITOR do
					hl.workspace_rule({
						workspace  = ws_id(slot, n),
						monitor    = monitor.name,
						persistent = true,
						default    = (n == 1),
					})
				end
			end

			for _, monitor in ipairs(hl.get_monitors()) do
				setup_monitor(monitor)
			end
			hl.on("monitor.added", setup_monitor)

			-- Slot of whichever monitor is focused right now (evaluated at keypress time).
			local function active_slot()
				local monitor = hl.get_active_monitor()
				return slot_of(monitor and monitor.name or monitor_order[1])
			end

			---- Keybindings ----
			hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
			hl.bind(mainMod .. " + C", hl.dsp.window.close())
			hl.bind(mainMod .. " + M", hl.dsp.exit())
			hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
			hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
			hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
			hl.bind(mainMod .. " + P", hl.dsp.window.pin())
			hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
			hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("noctalia msg session lock"))
			hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("noctalia msg screenshot-region"))

			hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
			hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
			hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
			hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

			-- Workspaces: SUPER+N focuses, SUPER+SHIFT+N sends the window, on the current monitor.
			for n = 1, WS_PER_MONITOR do
				local key = tostring(n)
				hl.bind(mainMod .. " + " .. key, function()
					hl.dispatch(hl.dsp.focus({ workspace = ws_id(active_slot(), n) }))
				end)
				hl.bind(mainMod .. " + SHIFT + " .. key, function()
					hl.dispatch(hl.dsp.window.move({ workspace = ws_id(active_slot(), n), follow = true }))
				end)
			end

			-- Monitors: SUPER+, / SUPER+. move focus to the previous / next monitor;
			-- add SHIFT to send the focused window there.
			hl.bind(mainMod .. " + comma",           hl.dsp.focus({ monitor = "-1" }))
			hl.bind(mainMod .. " + period",          hl.dsp.focus({ monitor = "+1" }))
			hl.bind(mainMod .. " + SHIFT + comma",   hl.dsp.window.move({ monitor = "-1", follow = true }))
			hl.bind(mainMod .. " + SHIFT + period",  hl.dsp.window.move({ monitor = "+1", follow = true }))

			hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))

			hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 80,  y = 0,   relative = true }), { repeating = true })
			hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.resize({ x = -80, y = 0,   relative = true }), { repeating = true })
			hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.resize({ x = 0,   y = -80, relative = true }), { repeating = true })
			hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.resize({ x = 0,   y = 80,  relative = true }), { repeating = true })

			hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
			hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

			hl.window_rule({ match = { class = "osu!" }, immediate = true })

			hl.layer_rule({
				name = "noctalia-blur",
				match = {
					namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
				},
				ignore_alpha = 0.5,
				blur = true,
				blur_popups = true,
			})
		'';
	};
}
