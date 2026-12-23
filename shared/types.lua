---@meta

---@alias ButcherCallbackName
---| 'lusty94_butcher:getPlayerItemAmount'
---| 'lusty94_butcher:get:PluckedChicken'
---| 'lusty94_butcher:get:ProcessedChicken'
---| 'lusty94_butcher:get:ChickenBreast'
---| 'lusty94_butcher:get:ChickenThighs'
---| 'lusty94_butcher:get:ChickenDrumSticks'
---| 'lusty94_butcher:get:ChickenWings'
---| 'lusty94_butcher:get:ChickenLegs'

---@alias ButcherItemName
---| 'pluckedchicken'
---| 'processedchicken'
---| 'butcherknife'
---| 'chickenbreast'
---| 'chickenthighs'
---| 'chickenwings'
---| 'chickendrumsticks'
---| 'chickenlegs'
---| 'chickenlegspack'
---| 'foodpackaging'
---| 'chickenbreastpack'
---| 'chickenthighspack'
---| 'chickenwingspack'
---| 'chickendrumstickspack'

---@alias PackedChickenItemName
---| 'chickenbreastpack'
---| 'chickenthighspack'
---| 'chickenwingspack'
---| 'chickendrumstickspack'
---| 'chickenlegspack'

---@class ButcherCallbackData
---@field allowedItems table<ButcherItemName, true> Items permitted in inventory callback reads
---@field callbackRequirements table<ButcherCallbackName, ButcherItemName[]> Items required by a callback

---@class ButcherConsumeRequirement
---@field item ButcherItemName
---@field amount integer
---@field remove? boolean Whether the item is removed. Defaults to true.

---@class ButcherSellItem
---@field price number

---@class ButcherSellingConfig
---@field chickenBreast ButcherSellItem
---@field chickenThighs ButcherSellItem
---@field chickenWings ButcherSellItem
---@field chickenDrumsticks ButcherSellItem
---@field chickenLegs ButcherSellItem

---@class ButcherJobArea
---@field name string
---@field coords vector3
---@field size vector3
---@field heading number
---@field icon string
---@field label string
---@field event? string
---@field serverEvent? string
---@field distance number

---@class ButcherAnimation
---@field dict string
---@field anim string

---@class ButcherSellingPed
---@field sellingLocation vector4
---@field sellingPedModel string

---@class ButcherConfig
---@field debugPoly boolean
---@field jobName string
---@field cashSymbol string
---@field blipEnable boolean
---@field blipCoords vector4
---@field pickTime integer
---@field pluckTime integer
---@field jobAreas ButcherJobArea[]
---@field pickChicken ButcherAnimation
---@field pluckChicken ButcherAnimation
---@field processChicken ButcherAnimation
---@field packChicken ButcherAnimation
---@field sellingLocation vector4
---@field sellingPedModel string
---@field sellingItems ButcherSellingConfig
