lib.registerContext({
    id = 'ProcessMenuButcher',
    title = locale('menu_title'),
    options = {
      {
        title = locale('menu_get_knife'),
        onSelect = function()
            TriggerServerEvent('lusty94_butcher:server:GiveItems', 1)
        end,
        icon = ItemImage('butcherknife'),
        image = ItemImage('butcherknife'),
        arrow = true,
      },
      {
        title = locale('menu_process_breast'),
        event = 'lusty94_butcher:client:ProcessChickenBreast',
        icon = ItemImage('chickenbreast'),
        image = ItemImage('chickenbreast'),
        arrow = true,
      },
      {
        title = locale('menu_process_thighs'),
        icon = ItemImage('chickenthighs'),
        image = ItemImage('chickenthighs'),
        event = 'lusty94_butcher:client:ProcessChickenThighs',
        arrow = true,
      },
      {
        title = locale('menu_process_wings'),
        icon = ItemImage('chickenwings'),
        image = ItemImage('chickenwings'),
        event = 'lusty94_butcher:client:ProcessChickenWings',
        arrow = true,
      },
      {
        title = locale('menu_process_drumsticks'),
        icon = ItemImage('chickendrumsticks'),
        image = ItemImage('chickendrumsticks'),
        event = 'lusty94_butcher:client:ProcessChickenDrumSticks',
        arrow = true,
      },
      
      {
        title = locale('menu_process_legs'),
        icon = ItemImage('chickenlegs'),
        image = ItemImage('chickenlegs'),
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
        icon = ItemImage('foodpackaging'),
        image = ItemImage('foodpackaging'),
        event = 'lusty94_butcher:client:GiveItems',
        arrow = true,
      },
      {
        title = locale('menu_pack_breast'),
        icon = ItemImage('chickenbreastpack'),
        image = ItemImage('chickenbreastpack'),
        event = 'lusty94_butcher:client:PackChickenBreast',
        arrow = true,
      },
      {
        title = locale('menu_pack_thighs'),
        icon = ItemImage('chickenthighspack'),
        image = ItemImage('chickenthighspack'),
        event = 'lusty94_butcher:client:PackChickenThighs',
        arrow = true,
      },
      {
        title = locale('menu_pack_wings'),
        icon = ItemImage('chickenwingspack'),
        image = ItemImage('chickenwingspack'),
        event = 'lusty94_butcher:client:PackChickenWings',
        arrow = true,
      },
      {
        title = locale('menu_pack_drumsticks'),
        icon = ItemImage('chickendrumstickspack'),
        image = ItemImage('chickendrumstickspack'),
        event = 'lusty94_butcher:client:PackChickenDrumSticks',
        arrow = true,
      },
      {
        title = locale('menu_pack_legs'),
        icon = ItemImage('chickenlegspack'),
        image = ItemImage('chickenlegspack'),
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