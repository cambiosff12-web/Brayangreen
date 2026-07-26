-- ============================================================
-- GREEN DUELS V2 - CONFIG LOAD / FINAL INITIALIZATION
-- ============================================================

loadPresetsFile()

local function loadConfig()
    if not _isfile(CONFIG_FILE) then return end
    local raw = _readfile(CONFIG_FILE)
    if not raw then return end
    local ok, cfg = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok or not cfg then return end
    if cfg.version ~= CONFIG_VERSION then return end

    if cfg.normalSpeed then State.normalSpeed = cfg.normalSpeed; if normalBox then normalBox.Text=tostring(cfg.normalSpeed) end end
    if cfg.carrySpeed then State.carrySpeed = cfg.carrySpeed; if carryBox then carryBox.Text=tostring(cfg.carrySpeed) end end
    if cfg.laggerSpeed then State.laggerSpeed = cfg.laggerSpeed; if laggerBox then laggerBox.Text=tostring(cfg.laggerSpeed) end end
    if cfg.laggerCarrySpeed then State.laggerCarrySpeed = cfg.laggerCarrySpeed; if laggerCarryBox then laggerCarryBox.Text=tostring(cfg.laggerCarrySpeed) end end
    if cfg.stealRadius then Steal.StealRadius = cfg.stealRadius; if stealRadBox then stealRadBox.Text=tostring(cfg.stealRadius) end end
    if cfg.stealDuration then Steal.StealDuration = cfg.stealDuration; if stealDurBox then stealDurBox.Text=tostring(cfg.stealDuration) end end
    if cfg.infJump ~= nil then State.infJumpEnabled = cfg.infJump; if setInfJump then pcall(setInfJump, cfg.infJump) end end
    if cfg.antiRagdoll ~= nil then State.antiRagdollEnabled = cfg.antiRagdoll; if setAntiRag then pcall(setAntiRag, cfg.antiRagdoll) end end
    if cfg.medusaCounter ~= nil then State.medusaCounterEnabled = cfg.medusaCounter; if setMedusaCounter then pcall(setMedusaCounter, cfg.medusaCounter) end end
    if cfg.batCounter ~= nil then State.batCounterEnabled = cfg.batCounter; if setBatCounter then pcall(setBatCounter, cfg.batCounter) end end
    if cfg.autoSteal ~= nil then Steal.AutoStealEnabled = cfg.autoSteal; if setInstaGrab then pcall(setInstaGrab, cfg.autoSteal) end end
    if cfg.antiLag ~= nil then State.antiLagEnabled = cfg.antiLag; if antiLagSetter then pcall(antiLagSetter, cfg.antiLag) end end
    if cfg.stretchedRes ~= nil then State.stretchedResEnabled = cfg.stretchedRes; if stretchSetter then pcall(stretchSetter, cfg.stretchedRes) end end
    if cfg.stretchFOV then State.stretchFOV = cfg.stretchFOV end
    if cfg.activeSky then applySky(cfg.activeSky); State.activeSky = cfg.activeSky end
    if cfg.nukeOpt ~= nil then State.nukeOpt = cfg.nukeOpt; if nukeSetter then pcall(nukeSetter, cfg.nukeOpt) end end
    if cfg.removeAcc ~= nil then State.removeAcc = cfg.removeAcc; if removeAccSetter then pcall(removeAccSetter, cfg.removeAcc) end end
    if cfg.tryardAnim ~= nil then State.tryardAnimEnabled = cfg.tryardAnim; if tryardSetter then pcall(tryardSetter, cfg.tryardAnim) end end
    if cfg.hideButtons ~= nil then State.stackButtonsHidden = cfg.hideButtons; if hideButtonsSetter then pcall(hideButtonsSetter, cfg.hideButtons) end end
    if cfg.lockButtons ~= nil then State.stackButtonsLocked = cfg.lockButtons; if lockButtonsSetter then pcall(lockButtonsSetter, cfg.lockButtons) end end
    if cfg.introEnabled ~= nil then State.introEnabled = cfg.introEnabled; if introSetter then pcall(introSetter, cfg.introEnabled) end end
    if cfg.autoTP ~= nil then State.autoTPEnabled = cfg.autoTP; if toggleSetters["autoTP"] then pcall(toggleSetters["autoTP"], cfg.autoTP) end end
    if cfg.autoTPHeight then State.autoTPHeight = cfg.autoTPHeight; if autoTPHeightBox then autoTPHeightBox.Text = tostring(cfg.autoTPHeight) end end

    if cfg.keys then
        for kName, kVal in pairs(cfg.keys) do
            if Keys[kName] ~= nil and Enum.KeyCode[kVal] then
                Keys[kName] = Enum.KeyCode[kVal]
            end
        end
        refreshAllKeybindButtons()
    end

    if cfg.stackPos and stackWrappers then
        for kName, posData in pairs(cfg.stackPos) do
            local wrapper = stackWrappers[kName]
            if wrapper and posData.xs and posData.xo and posData.ys and posData.yo then
                wrapper.Position = UDim2.new(posData.xs, posData.xo, posData.ys, posData.yo)
            end
        end
    end
end

saveConfig = function()
    local keysToSave = {}
    for kName, kVal in pairs(Keys) do
        keysToSave[kName] = kVal.Name
    end

    local stackPosToSave = {}
    for kName, wrapper in pairs(stackWrappers) do
        if wrapper then
            local pos = wrapper.Position
            stackPosToSave[kName] = {
                xs = pos.X.Scale, xo = pos.X.Offset,
                ys = pos.Y.Scale, yo = pos.Y.Offset
            }
        end
    end

    local cfg = {
        version = CONFIG_VERSION,
        normalSpeed = State.normalSpeed,
        carrySpeed = State.carrySpeed,
        laggerSpeed = State.laggerSpeed,
        laggerCarrySpeed = State.laggerCarrySpeed,
        stealRadius = Steal.StealRadius,
        stealDuration = Steal.StealDuration,
        infJump = State.infJumpEnabled,
        antiRagdoll = State.antiRagdollEnabled,
        medusaCounter = State.medusaCounterEnabled,
        batCounter = State.batCounterEnabled,
        autoSteal = Steal.AutoStealEnabled,
        antiLag = State.antiLagEnabled,
        stretchedRes = State.stretchedResEnabled,
        stretchFOV = State.stretchFOV,
        activeSky = State.activeSky,
        nukeOpt = State.nukeOpt,
        removeAcc = State.removeAcc,
        tryardAnim = State.tryardAnimEnabled,
        hideButtons = State.stackButtonsHidden,
        lockButtons = State.stackButtonsLocked,
        introEnabled = State.introEnabled,
        autoTP = State.autoTPEnabled,
        autoTPHeight = State.autoTPHeight,
        keys = keysToSave,
        stackPos = stackPosToSave
    }

    local ok, enc = pcall(function() return HttpService:JSONEncode(cfg) end)
    if ok and enc then
        pcall(function() _writefile(CONFIG_FILE, enc) end)
        if _G._VezyFlashSave then _G._VezyFlashSave(true) end
        return true
    end
    if _G._VezyFlashSave then _G._VezyFlashSave(false) end
    return false
end

requestSave = function()
    task.spawn(function()
        pcall(saveConfig)
    end)
end

-- Load configuration on boot
loadConfig()

-- Setup Tab Switching Logic
local tabButtons = {}
local function switchTab(tabName)
    currentPageName = tabName
    for name, page in pairs(tabPages) do
        page.Visible = (name == tabName)
    end
end

-- Final confirmation message
print("[Green Duels V2] Loaded successfully! Jump drop, TP Bat toggle, Blossom reset & 3-column layout active.")
end

Main()

