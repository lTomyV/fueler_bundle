Config = {}

Config.stations = {
    {
        id = 1, -- ONCE THIS ID IS SETT IT SHOULD NEVER BE CHANGED
        name = "Little Seoul",
        terminalCoords = vector3(-710.3, -905.8, 20.1),
        deliverFuelCoords = {x = -704.14, y = -934.03, z = 18.21, h = 87.66}, -- Coords for the prop that you deliver the fuel to
        cost = 1000,
    },
    {
        id = 2,
        name = "Palomino Creek",
        terminalCoords = vector3(0, 0, 0),
        deliverFuelCoords = {x = -810.3, y = -905.8, z = 20.1, h = 0.0}, -- Coords for the prop that you deliver the fuel to
        cost = 2000,
    },
}

Config.tanks_tiers = {
    {
        tier = 1,
        capacity = 100, -- Liters that this tier can hold
        price = 2000, -- DOESNT MATTER ON TIER 1 BECAUSE THEY GET IT FOR FREE
    },
    {
        tier = 2,
        capacity = 200, -- Liters that this tier can hold
        price = 4000, -- Cost to upgrade from tier 1 to tier 2
    },
    {
        tier = 3,
        capacity = 300, -- Liters that this tier can hold
        price = 8000, -- Cost to upgrade from tier 2 to tier 3
    },
    {
        tier = 4,
        capacity = 400, -- Liters that this tier can hold
        price = 16000, -- Cost to upgrade from tier 3 to tier 4
    },
    {
        tier = 5,
        capacity = 500, -- Liters that this tier can hold
        price = 32000, -- Cost to upgrade from tier 4 to tier 5
    },
    {
        tier = 6,
        capacity = 600, -- Liters that this tier can hold
        price = 64000, -- Cost to upgrade from tier 5 to tier 6
    }
}