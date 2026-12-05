local _, private = ...

-- Lua Globals --
local next = _G.next

-- RealUI --
local RealUI = private.RealUI
local L = RealUI.L

private.AddOns = {}
function RealUI:AddRealUIProfileToAddOn(addonName)
    --local loaded, finished = _G.C_AddOns.IsAddOnLoaded(addonName)
    if private.AddOns[addonName] and _G.C_AddOns.IsAddOnLoaded(addonName) then
        private.AddOns[addonName]()
    end
end

-- B322: add-ons whose RealUI profiles are written only where missing
-- (private.AddOnsIfMissing, filled by AddonData/<AddOn>.lua). The wizard runs
-- these on every setup; AddRealUIProfiles leaves them out, so a first-time
-- account never writes over a profile either. Reset paths
-- (AddRealUIProfileToAddOn, SetUpAddonProfile) still run the full writer.
private.AddOnsIfMissing = private.AddOnsIfMissing or {}
function RealUI:AddMissingRealUIProfiles()
    for addonName, func in next, private.AddOnsIfMissing do
        if _G.C_AddOns.IsAddOnLoaded(addonName) then
            func()
        end
    end
end

function RealUI:AddRealUIProfiles()
    -- self:Print("AddRealUIProfiles called")
    for addonName in next, private.AddOns do
        if not private.AddOnsIfMissing[addonName] then
            self:AddRealUIProfileToAddOn(addonName)
        end
    end
end

private.Profiles = {}
function RealUI:SetAddOnProfileToRealUI(addonName)
    if private.Profiles[addonName] and _G.C_AddOns.IsAddOnLoaded(addonName) then
        private.Profiles[addonName]()
    end
end
function RealUI:SetProfilesToRealUI()
    for addonName, func in next, private.Profiles do
        self:SetAddOnProfileToRealUI(addonName)
    end
end

function RealUI:SetUpAddonProfile(addonName, skipReload)
    self:AddRealUIProfileToAddOn(addonName)
    self:SetAddOnProfileToRealUI(addonName)

    if skipReload then return end
    self:ReloadUIDialog()
end

_G.StaticPopupDialogs["RealUI_ResetAddonProfile"] = {
    text = L["Patch_UpdateAddonSettings"],
    button1 = _G.YES,
    button2 = _G.NO,
    OnAccept = function(dialog)
        RealUI:SetUpAddonProfile(dialog.text.text_arg1)
    end,
    OnCancel = function() end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = false,
    notClosableByLogout = false,
}
