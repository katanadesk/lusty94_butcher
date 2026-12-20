for _, v in pairs(Config.InteractionLocations.JobAreas) do
    exports.ox_target:addBoxZone({
        name = v.name,
        coords = v.coords,
        size = v.size,
        rotation = v.heading,
        debug = Config.DebugPoly,
        options = {
            {
                name = v.name,
                groups = Config.CoreSettings.Job.Name,
                event = v.event,
                label = v.label,
                icon = v.icon,
                distance = v.distance,
            }
        }
    })
end