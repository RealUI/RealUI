local ADDON_NAME, private = ... -- luacheck: ignore

-- RealUI --
local RealUI = private.RealUI
local debug = RealUI.GetDebug("SystemIntegration")

-- System Integration Module
-- The events RealUI itself listens to, and the banners for a failed module or
-- layout switch
local SystemIntegration = {}

-- Integration State
local integrationState = {
    initialized = false,
    eventsRegistered = false,
    errorHandlersInstalled = false
}

-- Register system-wide event handlers
function SystemIntegration:RegisterEventHandlers()
    if integrationState.eventsRegistered then
        return true
    end

    debug("Registering system-wide event handlers...")

    -- Combat state tracking
    RealUI:RegisterEvent("PLAYER_REGEN_DISABLED", function()
        RealUI.inCombat = true
    end)

    RealUI:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        RealUI.inCombat = false
    end)

    -- Empty on purpose. AceEvent keeps one handler per event for an object, and
    -- DualSpecSystem and LayoutManager register this event on RealUI earlier.
    -- Without this one LayoutManager's would run, a layout check on every
    -- loading screen.
    RealUI:RegisterEvent("PLAYER_ENTERING_WORLD", function() end)

    -- UI scale changes
    RealUI:RegisterEvent("UI_SCALE_CHANGED", function()
        if RealUI.HuDPositioning then
            RealUI.HuDPositioning:CalculatePositions()
        end
    end)

    integrationState.eventsRegistered = true
    debug("Event handler registration complete")
    return true
end

-- Install comprehensive error handlers
function SystemIntegration:InstallErrorHandlers()
    if integrationState.errorHandlersInstalled then
        return true
    end

    debug("Installing error handlers...")

    -- Module error handler
    local originalEnableModule = RealUI.EnableModule
    RealUI.EnableModule = function(self2, moduleName) -- luacheck: ignore 432
        local success, err = pcall(originalEnableModule, self2, moduleName)
        if not success then
            debug("Error enabling module", moduleName, ":", err)
            if RealUI.FeedbackSystem then
                RealUI.FeedbackSystem:ShowError("Module Error", ("Failed to enable %s: %s"):format(moduleName, err))
            end
            return false
        end
        return true
    end

    -- Layout switch error handler
    if RealUI.LayoutManager then
        local originalSwitch = RealUI.LayoutManager.SwitchToLayout
        RealUI.LayoutManager.SwitchToLayout = function(self2, layoutId) -- luacheck: ignore 432
            local success, result = pcall(originalSwitch, self2, layoutId)
            if not success then
                debug("Error switching layout:", result)
                if RealUI.FeedbackSystem then
                    RealUI.FeedbackSystem:ShowError("Layout Error", "Failed to switch layout: " .. tostring(result))
                end
                return false
            end
            return result
        end
    end

    integrationState.errorHandlersInstalled = true
    debug("Error handler installation complete")
    return true
end

-- Resource management and cleanup
function SystemIntegration:ManageResources()
    debug("Managing system resources...")

    -- Schedule periodic garbage collection
    RealUI:ScheduleRepeatingTimer(function()
        if not RealUI.inCombat and RealUI.PerformanceMonitor then
            RealUI.PerformanceMonitor:PerformGarbageCollection()
        end
    end, 300) -- Every 5 minutes

    -- Monitor memory usage (only if enabled in settings)
    if RealUI.PerformanceMonitor and RealUI.db and RealUI.db.profile.settings.performanceMonitorEnabled == true then
        RealUI.PerformanceMonitor:StartMonitoring()
    end

    debug("Resource management configured")
end

-- Initialize system integration
function SystemIntegration:Initialize()
    if integrationState.initialized then
        return true
    end

    debug("Initializing system integration...")

    -- Register event handlers
    self:RegisterEventHandlers()

    -- Install error handlers
    self:InstallErrorHandlers()

    -- Set up resource management
    self:ManageResources()

    integrationState.initialized = true
    debug("System integration initialized successfully")

    return true
end

-- Expose SystemIntegration to RealUI
RealUI.SystemIntegration = SystemIntegration
