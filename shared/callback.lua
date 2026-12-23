---@type ButcherCallbackData
return {
    -- Items that the ox_lib callback is allowed to read from a player's inventory.
    allowedItems = {
        pluckedchicken = true,
        processedchicken = true,
        butcherknife = true,
        chickenbreast = true,
        chickenthighs = true,
        chickenwings = true,
        chickendrumsticks = true,
        chickenlegs = true,
        foodpackaging = true,
    },
    -- Items required by each named callback before the client can continue.
    callbackRequirements = {
        ['lusty94_butcher:get:PluckedChicken'] = {'pluckedchicken'},
        ['lusty94_butcher:get:ProcessedChicken'] = {'processedchicken', 'butcherknife'},
        ['lusty94_butcher:get:ChickenBreast'] = {'chickenbreast', 'foodpackaging'},
        ['lusty94_butcher:get:ChickenThighs'] = {'chickenthighs', 'foodpackaging'},
        ['lusty94_butcher:get:ChickenDrumSticks'] = {'chickendrumsticks', 'foodpackaging'},
        ['lusty94_butcher:get:ChickenWings'] = {'chickenwings', 'foodpackaging'},
        ['lusty94_butcher:get:ChickenLegs'] = {'chickenlegs', 'foodpackaging'},
    },
}
