-----------------------------------
-- Curio Merchant: private merit zone (instance vc_merit_zone). Written by the Curio installer; ROLLBACK removes it.
-- Everything is in modules/custom/late/vc_merit_zone.lua (xi.vcMeritZone); this file only hands the calls over.
-----------------------------------
local instanceObject = {}

local function Z()
    return xi.vcMeritZone
end

instanceObject.afterInstanceRegister = function(player)
    if Z() then
        Z().registered(player)
    end
end

instanceObject.onInstanceCreated = function(instance)
    if Z() then
        Z().created(instance)
    end
end

instanceObject.onInstanceCreatedCallback = function(player, instance)
    if Z() then
        Z().callback(player, instance)
    elseif instance then
        player:setInstance(instance)
        player:setPos(0, 0, 0, 0, instance:getZone():getID())
    end
end

instanceObject.onInstanceTimeUpdate = function(instance, elapsed)
    if Z() then
        Z().timeUpdate(instance, elapsed)
    end
end

instanceObject.onInstanceFailure = function(instance)
    if Z() then
        Z().failure(instance)
    else
        for _, v in pairs(instance:getChars()) do
            v:warp()
        end
    end
end

instanceObject.onInstanceProgressUpdate = function(instance, progress)
end

instanceObject.onInstanceComplete = function(instance)
end

instanceObject.onEventUpdate = function(player, csid, option, npc)
end

instanceObject.onEventFinish = function(player, csid, option, npc)
end

return instanceObject
