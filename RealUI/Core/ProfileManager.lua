local ADDON_NAME, private = ... -- luacheck: ignore

-- Lua Globals --
-- luacheck: globals next type pairs ipairs

-- RealUI --
local RealUI = private.RealUI
local debug = RealUI.GetDebug("ProfileManager")

-- Advanced Configuration Features
-- Provides configuration backup and restoration systems (/profilemgr). Backups
-- are kept in memory: a reload or logout drops them.

local ProfileManager = RealUI:NewModule("ProfileManager", "AceEvent-3.0")

function ProfileManager:OnInitialize()
    debug("ProfileManager:OnInitialize")

    self.db = RealUI.db
    self.backupHistory = {}
    self.maxBackups = 5
end

-- Make dest equal to source. In place, because modules hold on to these tables
-- and AceDB keeps its defaults on them.
local function CopyInto(dest, source)
    for key in pairs(dest) do
        if source[key] == nil then
            dest[key] = nil
        end
    end
    for key, value in pairs(source) do
        if type(value) == "table" then
            if type(dest[key]) ~= "table" then
                dest[key] = {}
            end
            CopyInto(dest[key], value)
        else
            dest[key] = value
        end
    end
end

-- Create backup of current configuration
function ProfileManager:CreateBackup(label)
    if not self.db then
        return false, "Database not available"
    end

    label = label or "manual"
    debug("Creating backup:", label)

    local backup = {
        label = label,
        timestamp = _G.time(),
        profileName = self.db:GetCurrentProfile(),
        profile = _G.CopyTable(self.db.profile),
        char = _G.CopyTable(self.db.char),
        modules = {}
    }
    for name, module in pairs(self.db.children or {}) do
        backup.modules[name] = _G.CopyTable(module.profile)
    end

    -- Add to backup history
    table.insert(self.backupHistory, 1, backup)

    -- Limit backup history
    while #self.backupHistory > self.maxBackups do
        table.remove(self.backupHistory)
    end

    debug("Backup created:", label, "Total backups:", #self.backupHistory)
    return true, backup
end

-- Restore configuration from backup
function ProfileManager:RestoreBackup(index)
    if not self.backupHistory or #self.backupHistory == 0 then
        return false, "No backups available"
    end

    -- Without a number: the newest that is not the undo copy of a restore, or
    -- restoring twice would bring back what the first one replaced
    if not index then
        index = 1
        for i, backup in ipairs(self.backupHistory) do
            if backup.label ~= "pre-restore" then
                index = i
                break
            end
        end
    end
    if index < 1 or index > #self.backupHistory then
        return false, "Invalid backup index"
    end

    local backup = self.backupHistory[index]
    debug("Restoring backup:", backup.label, "from", _G.date("%Y-%m-%d %H:%M:%S", backup.timestamp))

    if backup.profileName ~= self.db:GetCurrentProfile() then
        return false, ("it is of the profile %s, switch to that one first"):format(backup.profileName)
    end

    -- Create a backup before restoring
    self:CreateBackup("pre-restore")

    CopyInto(self.db.profile, backup.profile)
    CopyInto(self.db.char, backup.char)
    for name, profile in pairs(backup.modules) do
        CopyInto(self.db.children[name].profile, profile)
    end

    -- Modules read much of this once, at login
    RealUI:ReloadUIDialog()

    debug("Backup restored successfully")
    return true, backup
end

-- Get list of available backups
function ProfileManager:GetBackups()
    local backups = {}

    for i, backup in ipairs(self.backupHistory) do
        table.insert(backups, {
            index = i,
            label = backup.label,
            timestamp = backup.timestamp,
            profileName = backup.profileName,
            date = _G.date("%Y-%m-%d %H:%M:%S", backup.timestamp)
        })
    end

    return backups
end

-- Check if any backups exist
function ProfileManager:HasBackups()
    return self.backupHistory and #self.backupHistory > 0
end

-- Clear backup history
function ProfileManager:ClearBackups()
    debug("Clearing backup history")
    self.backupHistory = {}
    return true
end

-- Reset profile to defaults
function ProfileManager:ResetProfile(profileName)
    debug("Resetting profile:", profileName or "current")

    if not self.db then
        return false, "Database not available"
    end

    -- Create backup before reset
    self:CreateBackup("pre-reset")

    -- Reset profile
    if profileName then
        self.db:SetProfile(profileName)
    end

    self.db:ResetProfile()

    -- Notify other systems
    if RealUI.OnProfileUpdate then
        RealUI:OnProfileUpdate("OnProfileReset", self.db, profileName or self.db:GetCurrentProfile())
    end

    debug("Profile reset successfully")
    return true, nil
end

-- Get profile manager status
function ProfileManager:GetStatus()
    return {
        currentProfile = self.db and self.db:GetCurrentProfile() or "Unknown",
        backupCount = #self.backupHistory,
        maxBackups = self.maxBackups
    }
end

-- Print status to chat
function ProfileManager:PrintStatus()
    local status = self:GetStatus()

    print("=== Profile Manager Status ===")
    print(("Current Profile: %s"):format(status.currentProfile))
    print(("Backups: %d/%d"):format(status.backupCount, status.maxBackups))

    if #self.backupHistory > 0 then
        print("\nRecent Backups:")
        for i, backup in ipairs(self:GetBackups()) do
            if i <= 3 then
                print(("%d. %s - %s (%s)"):format(i, backup.label, backup.date, backup.profileName))
            end
        end
    end
end

-- Export for integration with other systems
RealUI.ProfileManager = ProfileManager
