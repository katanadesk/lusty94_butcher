local config = require 'shared.config'

for _, v in pairs(config.jobAreas) do
    exports.ox_target:addBoxZone({
        name = v.name,
        coords = v.coords,
        size = v.size,
        rotation = v.heading,
        debug = config.debugPoly,
        options = {
            {
                name = v.name,
                groups = config.jobName,
                event = v.event,
                serverEvent = v.serverEvent,
                label = v.label,
                icon = v.icon,
                distance = v.distance,
            }
        }
    })
end