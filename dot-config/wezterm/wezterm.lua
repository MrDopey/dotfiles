-- wezterm.lua

local wezterm = require("wezterm")

local config = {}

-- create a function to concatenate tables
-- https://www.tutorialspoint.com/lua/lua_merge_tables.htm
function TableConcat(t1, t2)
	for i = 1, #t2 do
		t1[#t1 + 1] = t2[i]
	end
	return t1
end

-- In newer versions of Wezterm, use the config object
if wezterm.config_builder then
	config = wezterm.config_builder()
end

-- Set the window background opacity to 0.7
config.window_background_opacity = 0.80
config.window_close_confirmation = "NeverPrompt"
config.skip_close_confirmation_for_processes_named = { "bash", "zsh", "fish", "tmux" }
config.color_scheme = "Monokai Remastered"

config.quick_select_patterns = {
	-- ssh pub key
	"ssh-(?:rsa|dss|ed25519|ecdsa)\\s+[A-Za-z0-9+/=]+?\\s(?:\\S+)?",
	-- claude resume <uid>
	"claude --resume [\\w-]+",
	-- claude resume "<title>"
	'claude --resume "[^"]+"',
	-- To resume this session: pi --session <id>
	[[(?<=To resume this session: )pi(?: --\S+ \S+)*]],
	-- pi --session <id>
	[[pi(?: --\S+ \S+)*]],
	-- codex resume 01a0c7e2-4908-7651-9202-e1347
	"codex resume [0-9a-f-]+",
	-- opencode -s ses_d3885f6caffebjKd73JuofRgue
	"opencode -s ses_[\\w]+",
	-- git remote
	"git@(?:\\w+:).+\\.git",
	-- hyperlinks
	"http?s://\\S+",
	-- Everything inside ( ), ensure pairing and doesn't fall off the edge
	[[(?<=\()[^)]+(?=\))]],
	-- Everything inside [ ]
	[[(?<=\[)[^])]+(?=\])]],
	-- Everything inside " "
	[[(?<=")[^"]+(?=")]],
	-- Everything inside ' '
	[[(?<=')[^']+(?=')]],

	-- Docker image names
	-- letters, numbers, -, / _
	"(?<=\\s\\s)[a-zA-Z0-9-\\/_]+",
	-- Docker image tags
	-- letters, numbers, -, / _ .
	"(?<=:)[a-zA-Z0-9-\\/_\\.]+",
}

local cmdMod = ""
local everythingMod = ""
local extraKeys = {}

-- Check if the current OS is macOS (Darwin)
if wezterm.target_triple:find("darwin") then
	-- macOS-specific settings here
	cmdMod = "CMD"
	everythingMod = "CMD|SHIFT"
	config.macos_window_background_blur = 20
	config.font_size = 15
elseif wezterm.target_triple:find("windows") then
	-- Windows-specific settings here
	cmdMod = "CTRL"
	everythingMod = "CTRL|SHIFT|ALT"
	config.default_domain = "WSL:Ubuntu-20.04"
	-- Wait until it comes out of nightly build
	-- config.kde_window_background_blur = true
elseif wezterm.target_triple:find("linux") then
	cmdMod = "SUPER"
	everythingMod = "SUPER|SHIFT"
end

if wezterm.target_triple:find("darwin") or wezterm.target_triple:find("linux") then
	extraKeys = TableConcat(extraKeys, {
		-- https://github.com/wezterm/wezterm/issues/253
		-- Make Option-Left equivalent to Alt-b which many line editors interpret as backward-word
		{ key = "LeftArrow", mods = "OPT", action = wezterm.action({ SendString = "\x1bb" }) },
		-- Make Option-Right equivalent to Alt-f; forward-word
		{ key = "RightArrow", mods = "OPT", action = wezterm.action({ SendString = "\x1bf" }) },
		-- Make alt + del, delete a word
		{ key = "Delete", mods = "OPT", action = wezterm.action({ SendString = "\x1bd" }) },
	})
end

local function page_key(key, pages)
	return wezterm.action_callback(function(window, pane)
		local process = pane:get_foreground_process_name()
		local name = process and process:match("([^/\\]+)$")
		-- Only take the key at a local shell prompt; unknown and remote processes get it.
		if not pane:is_alt_screen_active() and (name == "bash" or name == "zsh" or name == "fish") then
			window:perform_action(wezterm.action.ScrollByPage(pages), pane)
		else
			window:perform_action(wezterm.action.SendKey({ key = key }), pane)
		end
	end)
end

local other_keys = {
	{
		key = "w",
		mods = cmdMod,
		action = wezterm.action.CloseCurrentTab({ confirm = false }),
	},
	{
		key = "|",
		mods = everythingMod,
		action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "_",
		mods = everythingMod,
		action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "PageUp",
		mods = "NONE",
		action = page_key("PageUp", -0.5),
	},
	{
		key = "PageDown",
		mods = "NONE",
		action = page_key("PageDown", 0.5),
	},
}

config.keys = TableConcat(extraKeys, other_keys)

return config
