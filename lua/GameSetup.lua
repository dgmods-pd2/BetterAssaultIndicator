local BAI = BAI
if BAI:CheckLoadHook("GameSetup") then
    return
end
local EHI_Not_Installed = EHI == nil

Hooks:PostHook(GameSetup, "load", "BAI_GameSetup_load", function(self, data, ...) ---@param data table
    if data.EHIAssaultManager then
        managers.hud:SetCompatibleHost()
    end
    LuaNetworking:SendToPeer(1, BAI.SyncMessage, BAI.data.BAI_Q)
    BAI:LoadSync()
end)

if BAI:IsHost() and EHI_Not_Installed then
    dofile(BAI.LuaPath .. "compatibility/ehi.lua")
    Hooks:PostHook(GameSetup, "init_finalize", "BAI_GameSetup_init_finalize", function(...)
        BAI.EHISync:post_init()
    end)
    Hooks:PostHook(GameSetup, "save", "BAI_GameSetup_save", function(self, data, ...) ---@param data table
        BAI.EHISync:save(data)
    end)
elseif BAI:IsClient() and EHI_Not_Installed then
    Hooks:PreHook(GameSetup, "load", "BAI_GameSetup_load", function(self, data, ...) ---@param data table
        local state = data.EHIAssaultManager
        if state and BAI._cache.AssaultTime then
            BAI._cache.AssaultTime.difficulty = state.diff or 0
        end
    end)
end