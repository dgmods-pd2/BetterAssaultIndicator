local BAI = BAI
local function Host()
	if BAI._cache.AssaultType ~= BAI.Enum.AssaultType.None then
		return
	end
	BAI:UpdateAssaultState("control", true, true)
	local corner = managers.hud and managers.hud._hud_assault_corner
	if corner then
    	corner:SetBreakHook(true, 1)
		if not BAI:ASEnabledAndState("control") then
			BAI:CallEvent("MoveHUDList", corner)
		end
	else
		BAI:AddEvent(BAI.EventList.HUDAssaultCornerInit, function(hud)
			hud:SetBreakHook(true, 1)
		end)
	end
end

local function Client()
	if BAI._cache.AssaultType ~= BAI.Enum.AssaultType.None or not Global.statistics_manager.playing_from_start then
		return
	end
	BAI:SetBreakTimer()
	BAI:UpdateAssaultState("control")
	local corner = managers.hud and managers.hud._hud_assault_corner
	if corner then
		corner:SetBreakHook(true, 1)
		if not BAI:ASEnabledAndState("control") then
			BAI:CallEvent("MoveHUDList", corner)
		end
	else
		BAI:AddEvent(BAI.EventList.HUDAssaultCornerInit, function(hud)
			hud:SetBreakHook(true, 1)
		end)
	end
end

local original =
{
	init = GroupAIStateBase.init,
	load = GroupAIStateBase.load
}

function GroupAIStateBase:init(...)
	original.init(self, ...)
	if BAI:AreAssaultStatesDisabledInTheLevel() or not self._queue_police_upd_task then -- Don't run twice, please
		return
	end
	local server = BAI:IsHost()
	if (server and BAI._cache.level_id ~= "pbr2") or BAI:IsClient() then
		self:add_listener("BAI_EnemyWeaponsHot", {
			"enemy_weapons_hot"
		}, server and Host or Client)
	end
end

function GroupAIStateBase:load(...)
    original.load(self, ...)
    if not managers.hud then
        return
    end
    local law1team = self._teams and self._teams[tweak_data.levels:get_default_team_ID("combatant")]
    if law1team then
		if law1team.damage_reduction and managers.hud.SetCaptainBuff then
			managers.hud:SetCaptainBuff(law1team.damage_reduction or 0)
		elseif self._hunt_mode and managers.hud.SetEndlessClient then
			managers.hud:SetEndlessClient()
		end
	elseif self._hunt_mode and managers.hud.SetEndlessClient then
		managers.hud:SetEndlessClient()
    end
end

function GroupAIStateBase:GetAssaultState()
    return self._task_data and self._task_data.assault and self._task_data.assault.phase
end