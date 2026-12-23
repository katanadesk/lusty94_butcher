--██╗░░░░░██╗░░░██╗░██████╗████████╗██╗░░░██╗░█████╗░░░██╗██╗
--██║░░░░░██║░░░██║██╔════╝╚══██╔══╝╚██╗░██╔╝██╔══██╗░██╔╝██║
--██║░░░░░██║░░░██║╚█████╗░░░░██║░░░░╚████╔╝░╚██████║██╔╝░██║
--██║░░░░░██║░░░██║░╚═══██╗░░░██║░░░░░╚██╔╝░░░╚═══██║███████║
--███████╗╚██████╔╝██████╔╝░░░██║░░░░░░██║░░░░█████╔╝╚════██║
--╚══════╝░╚═════╝░╚═════╝░░░░╚═╝░░░░░░╚═╝░░░░╚════╝░░░░░░╚═╝

-- Thank you for downloading this script!
-- Adjust the options below to suit your server.

return {

    ---------------------------------------------------------------------------
    -- General
    ---------------------------------------------------------------------------
    debugPoly  = false,         -- Show polyzone outlines
    jobName    = 'butcher',     -- Job name as defined in your framework
    cashSymbol = '£',           -- Currency symbol used on your server

    ---------------------------------------------------------------------------
    -- Blip
    ---------------------------------------------------------------------------
    blipEnable = true,
    blipCoords = vector4(-71.64, 6266.92, 31.20, 27.88),

    ---------------------------------------------------------------------------
    -- Timers (ms)
    ---------------------------------------------------------------------------
    pickTime  = 5000,           -- Picking a chicken
    pluckTime = 10000,          -- Plucking a chicken

    ---------------------------------------------------------------------------
    -- Target Zones
    ---------------------------------------------------------------------------
    jobAreas = {
        { -- Duty
            name     = 'butcherduty',
            coords   = vector3(-70.16, 6256.38, 31.2),
            size     = vec3(0.5, 0.5, 0.5),
            heading  = 31.0,
            icon     = 'fa-solid fa-clipboard',
            label    = 'Toggle Duty',
            serverEvent    = 'qbx_butcher:server:ToggleDuty',
            distance = 1.5,
        },
        { -- Clothing
            name     = 'butcherclothing',
            coords   = vector3(-75.64, 6250.66, 31.09),
            size     = vec3(5.0, 1.0, 2.0),
            heading  = 120.14,
            icon     = 'fa-solid fa-shirt',
            label    = 'Change Clothing',
            event    = 'qb-clothing:client:openOutfitMenu',
            distance = 1.5,
        },
        { -- Step 1: Pick
            name     = 'butcherpickchicken',
            coords   = vector3(-69.06, 6249.45, 30.92),
            size     = vec3(2.0, 2.0, 2.0),
            heading  = 300.27,
            icon     = 'fa-solid fa-hand-point-up',
            label    = 'Pick Fresh Chicken',
            event    = 'lusty94_butcher:client:PickChicken',
            distance = 1.5,
        },
        { -- Step 2: Pluck
            name     = 'butcherpluckchicken',
            coords   = vector3(-89.33, 6234.58, 31.33),
            size     = vec3(3.0, 1.5, 1.0),
            heading  = 120.0,
            icon     = 'fa-solid fa-hand-point-up',
            label    = 'Pluck Fresh Chicken',
            event    = 'lusty94_butcher:client:PluckChicken',
            distance = 1.5,
        },
        { -- Step 3: Process
            name     = 'butcherpreparechicken',
            coords   = vector3(-79.03, 6228.83, 31.08),
            size     = vec3(2.5, 2.0, 1.0),
            heading  = 123.13,
            icon     = 'fa-solid fa-hand-point-up',
            label    = 'Process Plucked Chicken',
            event    = 'lusty94_butcher:client:ProcessChicken',
            distance = 1.5,
        },
        { -- Step 4: Prepare
            name     = 'butcherprocesschicken',
            coords   = vector3(-99.79, 6210.99, 31.03),
            size     = vec3(2.5, 2.0, 1.0),
            heading  = 43.63,
            icon     = 'fa-solid fa-hand-point-up',
            label    = 'Prepare Processed Chicken',
            event    = 'lusty94_butcher:client:ProcessChickenMenu',
            distance = 1.5,
        },
        { -- Step 5: Pack
            name     = 'butcherpackchicken',
            coords   = vector3(-103.98, 6206.8, 31.03),
            size     = vec3(2.5, 2.0, 1.0),
            heading  = 43.63,
            icon     = 'fa-solid fa-hand-point-up',
            label    = 'Pack Chicken Products',
            event    = 'lusty94_butcher:client:PackChickenMenu',
            distance = 1.5,
        },
    },

    ---------------------------------------------------------------------------
    -- Animations
    ---------------------------------------------------------------------------
    pickChicken    = { dict = "mini@repair",                         anim = "fixing_a_player" },
    pluckChicken   = { dict = "mini@repair",                         anim = "fixing_a_player" },
    processChicken = { dict = "amb@prop_human_bbq@male@idle_a",      anim = "idle_b" },
    packChicken    = { dict = "mini@repair",                         anim = "fixing_a_player" },

    ---------------------------------------------------------------------------
    -- Selling
    ---------------------------------------------------------------------------
    sellingLocation = vector4(-111.69, 6195.82, 30.03, 310.19), -- Ped spawn location
    sellingPedModel = 's_m_y_factory_01',                       -- Ped model

    sellingItems = { -- Price per unit
        chickenBreast     = { price = 14 },
        chickenThighs     = { price = 10 },
        chickenWings      = { price = 8 },
        chickenDrumsticks = { price = 8 },
        chickenLegs       = { price = 5 },
    },
}