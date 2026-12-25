local ADDON_NAME, private = ...

-- Lua Globals --
-- luacheck: globals ipairs type collectgarbage

-- RealUI --
local RealUI = private.RealUI
local debug = RealUI.GetDebug("ResourceManager")

-- Resource Manager
-- The "Resource Warning" banner, while the performance monitor setting is on
local ResourceManager = {}

-- Resource tracking
local resourceState = {
    memoryUsage = 0,
    cpuUsage = 0,
    memoryBackoffUntil = 0,
    cpuBackoffUntil = 0
}

-- Resource thresholds
local THRESHOLDS = {
    MEMORY_CRITICAL = 100 * 1024, -- 100 MB
    CPU_CRITICAL = 100, -- 100ms per frame
    MEMORY_CHECK_INTERVAL = 120, -- 2 minutes
    CPU_CHECK_INTERVAL = 120, -- 2 minutes
    FAILURE_BACKOFF_INTERVAL = 600 -- 10 minutes after expensive API failures
}

local RELATED_ADDONS = {
    "RealUI_Config",
    "RealUI_Bugs",
    "RealUI_Chat",
    "RealUI_CombatText",
    "RealUI_Inventory",
    "RealUI_Skins",
    "RealUI_Tooltips"
}

-- Get current memory usage
function ResourceManager:GetMemoryUsage()
    local now = _G.GetTime()

    if now < (resourceState.memoryBackoffUntil or 0) then
        return resourceState.memoryUsage
    end

    if now - (resourceState.lastMemoryCheck or 0) < THRESHOLDS.MEMORY_CHECK_INTERVAL then
        return resourceState.memoryUsage
    end

    local okUpdate = pcall(_G.UpdateAddOnMemoryUsage)
    if not okUpdate then
        debug("UpdateAddOnMemoryUsage failed; enabling temporary backoff")
        resourceState.memoryUsage = resourceState.memoryUsage > 0 and resourceState.memoryUsage or collectgarbage("count")
        resourceState.lastMemoryCheck = now
        resourceState.memoryBackoffUntil = now + THRESHOLDS.FAILURE_BACKOFF_INTERVAL
        return resourceState.memoryUsage
    end

    local okMain, memory = pcall(_G.GetAddOnMemoryUsage, ADDON_NAME)
    if not okMain then
        memory = collectgarbage("count")
    else
        for _, addon in ipairs(RELATED_ADDONS) do
            local okLoaded, loaded = pcall(_G.C_AddOns.IsAddOnLoaded, addon)
            if okLoaded and loaded then
                local okAddon, addonUsage = pcall(_G.GetAddOnMemoryUsage, addon)
                if okAddon and type(addonUsage) == "number" then
                    memory = memory + addonUsage
                end
            end
        end
    end

    resourceState.memoryUsage = memory
    resourceState.lastMemoryCheck = now
    return memory
end

-- Get current CPU usage
function ResourceManager:GetCPUUsage()
    if not resourceState.cpuMonitoringAvailable then
        local scriptProfile = _G.GetCVar and _G.GetCVar("scriptProfile")
        resourceState.cpuMonitoringAvailable = scriptProfile == "1"
    end

    if not resourceState.cpuMonitoringAvailable then
        resourceState.cpuUsage = 0
        return 0
    end

    local now = _G.GetTime()

    if now < (resourceState.cpuBackoffUntil or 0) then
        return resourceState.cpuUsage
    end

    if now - (resourceState.lastCPUCheck or 0) < THRESHOLDS.CPU_CHECK_INTERVAL then
        return resourceState.cpuUsage
    end

    local okUpdate = pcall(_G.UpdateAddOnCPUUsage)
    if not okUpdate then
        debug("UpdateAddOnCPUUsage failed; enabling temporary backoff")
        resourceState.cpuUsage = 0
        resourceState.lastCPUCheck = now
        resourceState.cpuBackoffUntil = now + THRESHOLDS.FAILURE_BACKOFF_INTERVAL
        return 0
    end

    local okMain, cpu = pcall(_G.GetAddOnCPUUsage, ADDON_NAME)
    if not okMain then
        cpu = 0
    else
        for _, addon in ipairs(RELATED_ADDONS) do
            local okLoaded, loaded = pcall(_G.C_AddOns.IsAddOnLoaded, addon)
            if okLoaded and loaded then
                local okAddon, addonUsage = pcall(_G.GetAddOnCPUUsage, addon)
                if okAddon and type(addonUsage) == "number" then
                    cpu = cpu + addonUsage
                end
            end
        end
    end

    resourceState.cpuUsage = cpu
    resourceState.lastCPUCheck = now
    return cpu
end

-- Check resource thresholds
function ResourceManager:CheckThresholds()
    local memory = self:GetMemoryUsage()
    local cpu = self:GetCPUUsage()

    if memory >= THRESHOLDS.MEMORY_CRITICAL then
        self:ShowResourceWarning("memory", memory, "KB")
    end
    if cpu >= THRESHOLDS.CPU_CRITICAL then
        self:ShowResourceWarning("cpu", cpu, "ms")
    end
end

function ResourceManager:ShowResourceWarning(resource, value, unit)
    local message = ("High %s usage detected: %.2f %s"):format(resource, value, unit)
    debug(message)

    if RealUI.FeedbackSystem and RealUI.FeedbackSystem.ShowWarning then
        RealUI.FeedbackSystem:ShowWarning("Resource Warning", message)
    end
end

-- Start resource monitoring
function ResourceManager:StartMonitoring()
    debug("Starting resource monitoring...")

    -- Monitor resources at the same interval as the data refresh (2 minutes)
    -- The underlying GetMemoryUsage/GetCPUUsage calls are throttled to this
    -- interval anyway, so checking more often just wastes timer callbacks.
    RealUI:ScheduleRepeatingTimer(function()
        self:CheckThresholds()
    end, THRESHOLDS.MEMORY_CHECK_INTERVAL)

    debug("Resource monitoring started")
end

-- Initialize resource manager
function ResourceManager:Initialize()
    debug("Initializing resource manager...")

    -- ResourceManager is gated behind the performanceMonitorEnabled setting
    -- (default: off).  Only start the repeating timers when the user has
    -- explicitly opted in via the Systems config panel.
    local settings = RealUI.db and RealUI.db.profile and RealUI.db.profile.settings
    if not (settings and settings.performanceMonitorEnabled == true) then
        debug("Resource monitoring disabled by settings.performanceMonitorEnabled")
        return
    end

    -- Start monitoring
    self:StartMonitoring()

    debug("Resource manager initialized")
end

-- Expose ResourceManager to RealUI
RealUI.ResourceManager = ResourceManager
