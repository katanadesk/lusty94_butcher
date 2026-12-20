lib.registerContext({
    id = 'ProcessMenuButcher',
    title = locale('menu_title'),
    options = {
      {
        title = locale('menu_get_knife'),
        icon = 'nui://ox_inventory/web/images/butcherknife.png',
        image = 'nui://ox_inventory/web/images/butcherknife.png',
        arrow = true,
        onSelect = function()
            TriggerServerEvent('lusty94_butcher:server:GiveItems', 1)
        end,
      },
      {
        title = locale('menu_process_breast'),
        event = 'lusty94_butcher:client:ProcessChickenBreast',
        icon = 'nui://ox_inventory/web/images/chickenbreast.png',
        image = 'nui://ox_inventory/web/images/chickenbreast.png',
        arrow = true,
      },
      {
        title = locale('menu_process_thighs'),
        icon = 'nui://ox_inventory/web/images/chickenthighs.png',
        image = 'nui://ox_inventory/web/images/chickenthighs.png',
        event = 'lusty94_butcher:client:ProcessChickenThighs',
        arrow = true,
      },
      {
        title = locale('menu_process_wings'),
        icon = 'nui://ox_inventory/web/images/chickenwings.png',
        image = 'nui://ox_inventory/web/images/chickenwings.png',
        event = 'lusty94_butcher:client:ProcessChickenWings',
        arrow = true,
      },
      {
        title = locale('menu_process_drumsticks'),
        icon = 'nui://ox_inventory/web/images/chickendrumsticks.png',
        image = 'nui://ox_inventory/web/images/chickendrumsticks.png',
        event = 'lusty94_butcher:client:ProcessChickenDrumSticks',
        arrow = true,
      },
      
      {
        title = locale('menu_process_legs'),
        icon = 'nui://ox_inventory/web/images/chickenlegs.png',
        image = 'nui://ox_inventory/web/images/chickenlegs.png',
        event = 'lusty94_butcher:client:ProcessChickenLegs',
        arrow = true,
      },
      
    }
})



lib.registerContext({
    id = 'PackMenuButcher',
    title = locale('menu_title'),
    options = {
      {
        title = locale('menu_get_packaging'),
        icon = 'nui://ox_inventory/web/images/foodpackaging.png',
        image = 'nui://ox_inventory/web/images/foodpackaging.png',
        event = 'lusty94_butcher:client:GiveItems',
        arrow = true,
      },
      {
        title = locale('menu_pack_breast'),
        icon = 'nui://ox_inventory/web/images/chickenbreastpack.png',
        image = 'nui://ox_inventory/web/images/chickenbreastpack.png',
        event = 'lusty94_butcher:client:PackChickenBreast',
        arrow = true,
      },
      {
        title = locale('menu_pack_thighs'),
        icon = 'nui://ox_inventory/web/images/chickenthighspack.png',
        image = 'nui://ox_inventory/web/images/chickenthighspack.png',
        event = 'lusty94_butcher:client:PackChickenThighs',
        arrow = true,
      },
      {
        title = locale('menu_pack_wings'),
        icon = 'nui://ox_inventory/web/images/chickenwingspack.png',
        image = 'nui://ox_inventory/web/images/chickenwingspack.png',
        event = 'lusty94_butcher:client:PackChickenWings',
        arrow = true,
      },
      {
        title = locale('menu_pack_drumsticks'),
        icon = 'nui://ox_inventory/web/images/chickendrumstickspack.png',
        image = 'nui://ox_inventory/web/images/chickendrumstickspack.png',
        event = 'lusty94_butcher:client:PackChickenDrumSticks',
        arrow = true,
      },
      {
        title = locale('menu_pack_legs'),
        icon = 'nui://ox_inventory/web/images/chickenlegspack.png',
        image = 'nui://ox_inventory/web/images/chickenlegspack.png',
        event = 'lusty94_butcher:client:PackChickenLegs',
        arrow = true,
      },
      
    }
})





--------------------------< EVENTS >----------------------

RegisterNetEvent('lusty94_butcher:client:ProcessChickenMenu', function()
    lib.showContext('ProcessMenuButcher')
end)

RegisterNetEvent('lusty94_butcher:client:PackChickenMenu', function()
    lib.showContext('PackMenuButcher')
end)