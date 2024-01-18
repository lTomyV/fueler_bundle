Config = {}

Config.job = {
    requiered = false,
    name = 'fueler',
}

Config.startMissionNPC = {
    model = 's_m_m_pilot_02',
    coords = {x = -4.0, y = -2537.5, z = 6.15, h = 333.0},
    text = 'Press ~g~[~s~E~g~]~s~ to start a ~y~Oil Extration~s~ mission',
    vehicle = 'mtanker2',
    vehCoords = {x = -6.6, y = -2531.08, z = 6.11, h = 239.0},
    
    rentTruckCost = 1000,
    percentWhenReturn = 50, -- Percent of the money you get back when you return the truck (0-100)
}

Config.extractOil = {
    coords = vector3(-25, -2518, 6),
    timeToFillEachUnit = 5, -- Seconds
    item = 'raw_oil',
    text = 'Press ~g~[~s~E~g~]~s~ to start the ~y~Oil~s~ extraction',
}

Config.refineOil = {
    coords = vector3(121.98, -2426.43, 6.07),
    timeToRefineEachUnit = 5, -- Seconds
    item = 'oil_barrel',
    text = 'Press ~g~[~s~E~g~]~s~ to start the ~y~Oil~s~ refining',
}

Config.fuelRequestsNPC = {
    model = 's_m_m_pilot_02',
    coords = {x = 153.3, y = -2419.3, z = 6.03, h = 226.0},
    text = 'Press ~g~[~s~E~g~]~s~ to see the ~y~Fuel Requests~s~',
}

Config.deliverFuel = {
    text = 'Press ~g~[~s~E~g~]~s~ to deliver the ~y~Fuel~s~',
    prop = 'prop_roofpipe_03',
    minutes = 15, -- Time in minutes the player has to deliver the fuel
}

Config.blips = {
    rentTruck = {
        sprite = 67,
        color = 5,
        scale = 0.8,
        name = 'Rent a truck',
    },
    extractOil = {
        sprite = 67,
        color = 5,
        scale = 0.8,
        name = 'Extract oil',
    },
    refineOil = {
        sprite = 67,
        color = 5,
        scale = 0.8,
        name = 'Refine oil',
    },
    fuelRequests = {
        sprite = 67,
        color = 5,
        scale = 0.8,
        name = 'Fuel Requests',
    },
    delivery = {
        sprite = 67,
        color = 5,
        scale = 0.8,
        name = 'Delivery',
    },
}

Config.messages = {
    returnTruck = 'Press ~g~[~s~E~g~]~s~ to return the truck',
    not_in_vehicle = 'You need to be in the designed vehicle for this',
    extractionStarted = 'Extraction started, press [E] to cancel anytime',
    oilExtracted = 'You got x1 Raw oil',
    tooFarFromExtraction = 'You got too far from the extraction point',
    oilRefined = 'x1 Raw oil => x1 Oil barrel',
    not_enough_oil = 'You dont have any Raw oil left',
    tooFarFromRefinery = 'You got too far from the refinery point',
    not_enough_fuel = 'You dont have enough refined fuel to complete this order',
    not_truck = 'You need to be in the designed truck for this',
    not_enough_cash = 'You dont have enough cash',
    delivery_started = 'Delivery started!',
    not_in_truck = 'The tanker needs to be closer',
}