if BAI:CheckLoadHook("CrimeSpreeManager") then
    return
end

function CrimeSpreeManager:DoesServerHasAssaultExtenderModifier()
    local server_modifiers = self._global.server_modifiers or {}
	for _, data in pairs(server_modifiers) do
        if data.id == "assault_extender" then
            return true
		end
    end
    return false
end