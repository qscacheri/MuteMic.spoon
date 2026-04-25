local obj = {}
obj.__index = obj

-- Metadata
obj.name = "MuteMic"
obj.version = "1.0"
obj.author = "qscacheri <qscacheri@github.com>"
obj.homepage = "https://quin.codes"
obj.license = "MIT - https://opensource.org/licenses/MIT"

function obj:set_mute_all_audio_device(mute)
    local input_devices = hs.audiodevice.allInputDevices()
    for _, device in ipairs(input_devices) do
        print("Toggling mute for input device: " .. device:name())
        if device:muted() ~= mute then
            device:setMuted(mute)
        end
    end
end

function obj:toggle_mute_all_audio_device()
    local mic = hs.audiodevice.defaultInputDevice()
    if mic:muted() then
        obj:set_mute_all_audio_device(false)
    else
        obj:set_mute_all_audio_device(true)
    end
end

-- function obj:onKeyDown()
--     local img = hs.image.imageFromPath("./images/sf/speaker.circle.fill.svg")
--     hs.alert.showWithImage("", img, alert_style)
--     set_mute_all_audio_device(false)
-- end
--
-- function obj:onKeyUp()
-- end


function obj:updateMenu(muted)
    print("Updating menu with muted state: " .. tostring(muted))
    if muted == -1 then
        muted = hs.audiodevice.defaultInputDevice():muted()
    end

    if muted then
        if obj.mutedImg == nil then
            local mutedImgPath = hs.spoons.scriptPath() .. "/microphone.slash.svg"
            obj.mutedImg = hs.image.imageFromPath(mutedImgPath)
        end
        obj.mute_menu:setIcon(obj.mutedImg)
    else
        if obj.unmutedImg == nil then
            local unmutedImgPath = hs.spoons.scriptPath() .. "/microphone.svg"
            obj.unmutedImg = hs.image.imageFromPath(unmutedImgPath)
        end
        obj.mute_menu:setIcon(obj.unmutedImg)
    end
end

function obj:bindHotkeys(mapping, latch_timeout)
    if (self.hotkey) then
        self.hotkey:delete()
    end
    local mods = mapping[1]
    local key = mapping[2]
    if latch_timeout then
        self.hotkey = hs.hotkey.bind(mods, key, function()
            self:toggle_mute_all_audio_device()
            self.time_since_mute = hs.timer.secondsSinceEpoch()
            obj:updateMenu(-1)
        end, function()
            if hs.timer.secondsSinceEpoch() > self.time_since_mute + latch_timeout then
                self:toggle_mute_all_audio_device()
            end
            obj:updateMenu(-1)
        end)
    else
        self.hotkey = hs.hotkey.bind(mods, key, function()
            self:toggle_mute_all_audio_device()
            obj:updateMenu(-1)
        end)
    end
end

function obj:init()
    obj.time_since_mute = 0
    obj.mute_menu = hs.menubar.new()
    hs.audiodevice.watcher.setCallback(function(event)
        if event == "dInMuteChanged" then
            obj:updateMenu(-1)
        end
    end)
    hs.audiodevice.watcher.start()
    self.updateMenu(-1)
end

return obj
