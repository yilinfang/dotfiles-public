-- Define your modifier keys in one place for easy changing
-- (Karabiner maps Caps Lock to ctrl+alt+shift)
local hyper = { 'ctrl', 'alt', 'shift' } -- Change this line to modify all shortcuts at once
local hyperCmd = { 'ctrl', 'alt', 'shift', 'cmd' } -- hyper + cmd, for extra shortcuts

-- Helpers ---------------------------------------------------------------------

-- Function to display a notification
local function notify(message)
  hs.notify.new({ title = 'Hammerspoon', informativeText = message }):send()
end

-- Function to open an application, with a notification on failure
local function launch(app)
  return function()
    if hs.application.launchOrFocus(app) then
      -- notify('Launched ' .. app)
    else
      notify('Failed to launch ' .. app)
    end
  end
end

-- Function to open a URL, with a notification on failure
local function open(url)
  return function()
    -- notify('Opening ' .. url)
    if not hs.urlevent.openURL(url) then
      notify('Failed to open ' .. url)
    end
  end
end

-- Toggle keep-mac-awake (caffeinate -dimsu)
-- Hammerspoon does not load the shell PATH, so use the absolute path.
local keepMacAwake = os.getenv('HOME') .. '/.chezmoi/dotfiles/bin/keep-mac-awake'

local function runKeepMacAwake(action, callback)
  local task = hs.task.new(keepMacAwake, function(_, stdOut, stdErr)
    local output = ((stdOut or '') .. (stdErr or '')):gsub('%s+$', '')
    callback(output)
  end, { action })

  if not (task and task:start()) then
    notify('Failed to run ' .. keepMacAwake)
  end
end

local function isKeepAwakeRunning(status)
  return status:find('is running with PID', 1, true) ~= nil
end

local function toggleKeepAwake()
  runKeepMacAwake('status', function(status)
    runKeepMacAwake(isKeepAwakeRunning(status) and 'stop' or 'start', hs.alert.show)
  end)
end

-- Start keep-mac-awake if it is not already running
local function ensureKeepAwake()
  runKeepMacAwake('status', function(status)
    if not isKeepAwakeRunning(status) then
      runKeepMacAwake('start', hs.alert.show)
    end
  end)
end

-- Shortcuts -------------------------------------------------------------------

local shortcuts = {
  -- Modifiers, Key, Action

  -- General Shortcuts for Applications
  { hyper, 'return', launch('kitty') },
  -- { hyper, 'return', launch('Ghostty') },
  { hyperCmd, 'return', launch('OpenInTerminal-Lite') },
  { hyper, 'E', launch('Finder') },
  -- { hyper, 'B', launch('Google Chrome') },
  { hyper, 'B', launch('Brave Browser') },
  { hyper, 'C', launch('Visual Studio Code') },
  -- { hyper, 'C', launch('Zed') },
  { hyper, 'Z', launch('Zed') },
  { hyper, 'P', launch('Enpass') },
  { hyper, 'W', launch('WeChat') },
  { hyper, 'T', launch('RTM') },
  { hyper, 'S', launch('Spotify') },
  { hyper, 'A', launch('Antinote') },
  { hyper, 'N', launch('UpNote') },
  { hyper, 'M', launch('Mole') },
  { hyper, 'R', launch('Rex') },

  -- General Shortcuts for Links
  { hyper, 'G', open('https://chatgpt.com/') }, -- ChatGPT

  -- Other Shortcuts
  -- Toggle keep-mac-awake
  { hyperCmd, 'A', toggleKeepAwake },
}

-- Create all shortcuts
for _, s in ipairs(shortcuts) do
  hs.hotkey.bind(s[1], s[2], s[3])
end

-- Reload Hammerspoon config
-- NOTE: One important detail to call out here is that hs.reload() destroys the current Lua interpreter and creates a
-- new one. Any code after hs.reload() in the same function would not be called.
hs.hotkey.bind(hyperCmd, 'R', hs.reload)

-- Start keep-mac-awake when Hammerspoon starts or the config loads
ensureKeepAwake()

-- Show notification after reload
hs.alert.show('Hammerspoon config loaded')
