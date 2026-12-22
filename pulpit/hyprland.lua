-- Orbita: Hyprland ustawiony tak, zeby dalo sie go uzywac sama mysza.
local dom  = os.getenv("HOME")
local qs   = "qs -p " .. (os.getenv("ORBITA_PULPIT") or "/usr/share/orbita")
local function pulpit(co) return hl.dsp.exec_cmd(qs .. " ipc call orbita " .. co) end

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QS_ICON_THEME", "Papirus-Dark")

hl.on("hyprland.start", function()
  hl.exec_cmd(qs)
  hl.exec_cmd("[ -d /run/archiso ] || hypridle -c /usr/share/orbita/bezczynnosc.conf")
  hl.exec_cmd("command -v /usr/lib/hyprpolkitagent/hyprpolkitagent && /usr/lib/hyprpolkitagent/hyprpolkitagent")
end)

hl.config({
  general = {
    gaps_in = 5, gaps_out = 12, border_size = 2, layout = "dwindle",
    resize_on_border = true, extend_border_grab_area = 12,
    col = { active_border = "rgba(ffd75eff)", inactive_border = "rgba(39407aff)" },
    snap = { enabled = true },
  },
  decoration = {
    rounding = 12,
    shadow = { enabled = true, range = 22, render_power = 3, color = "rgba(00000077)" },
    blur = { enabled = true, size = 7, passes = 2 },
  },
  misc = { disable_hyprland_logo = true, force_default_wallpaper = 0, focus_on_activate = true, new_float_force_onscreen = 1, disable_splash_rendering = true },
  input = { kb_layout = "pl", follow_mouse = 2, touchpad = { natural_scroll = true } },
  dwindle = { preserve_split = true },
  ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.curve("mieka",   { type = "bezier", points = { {0.2, 0.9}, {0.25, 1} } })
hl.curve("start",   { type = "bezier", points = { {0.5, 0}, {0.75, 0} } })
hl.curve("sprezyna", { type = "spring", mass = 1, stiffness = 210, damping = 19 })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4,   spring = "sprezyna", style = "popin 72%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2,   bezier = "start", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4,   spring = "sprezyna" })
hl.animation({ leaf = "layers",      enabled = true, speed = 2.5, bezier = "mieka", style = "fade" })
hl.animation({ leaf = "fade",        enabled = true, speed = 2.5, bezier = "mieka" })
hl.animation({ leaf = "border",      enabled = true, speed = 5,   bezier = "mieka" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 4,   bezier = "mieka", style = "slidefade 25%" })

-- Okna plywaja jak w Windowsie. "Obok siebie" wlacza sie w panelu ustawien.
local plywaja = hl.window_rule({ name = "orbita-plywaja", match = { class = ".*" }, float = true, center = true })
hl.window_rule({ name = "orbita-ustawienia", match = { class = "^orbita-ustawienia$" }, size = "820 540", center = true })
hl.window_rule({ name = "orbita-instalator", match = { class = "^orbita-instalator$" }, size = "860 600", center = true })
-- Te programy otwieraja sie same za male
hl.window_rule({ name = "orbita-duze", match = { class = "^(firefox|org.kde.(dolphin|kate|okular|gwenview|haruna|elisa|ark))$" }, size = "monitor_w*0.72 monitor_h*0.76", center = true })
hl.window_rule({ name = "orbita-terminal", match = { class = "^org.kde.konsole$" }, size = "monitor_w*0.58 monitor_h*0.62", center = true })
function orbita_obok(tak)
  plywaja:set_enabled(not tak)
  for _, w in ipairs(hl.get_windows()) do
    hl.dispatch(hl.dsp.window.float({ action = tak and "disable" or "enable", window = w }))
  end
end
hl.layer_rule({ name = "orbita-szklo", match = { namespace = "^orbita-(pasek|dok|menu|panel)$" }, blur = true, ignore_alpha = 0.3 })

-- Skroty znane z Windowsa
hl.bind("SUPER + SUPER_L", pulpit("menu"), { release = true })
hl.bind("ALT + F4",        hl.dsp.window.close())
hl.bind("SUPER + Q",       hl.dsp.window.close())
hl.bind("ALT + Tab",       hl.dsp.window.cycle_next())
hl.bind("SUPER + up",      hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind("SUPER + down",    pulpit("schowaj"))
hl.bind("SUPER + E",       hl.dsp.exec_cmd("dolphin"))
hl.bind("SUPER + T",       hl.dsp.exec_cmd("konsole"))
hl.bind("SUPER + I",       pulpit("panel"))
hl.bind("SUPER + L",       hl.dsp.exec_cmd("orbita-blokada"))
hl.bind("SUPER + F1",      pulpit("pomoc"))
hl.bind("Print",           hl.dsp.exec_cmd("orbita-zrzut"))
for i = 1, 4 do
  hl.bind("SUPER + " .. i,         hl.dsp.focus({ workspace = i }))
  hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
