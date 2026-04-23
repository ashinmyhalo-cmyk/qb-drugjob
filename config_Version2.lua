Config = {}

Config.JobName = "drugdealer"
Config.JobLabel = "Drug Dealer"

-- Starting location
Config.StartLocation = {
    coords = vector3(425.5, -975.3, 29.4),
    heading = 180.0,
    range = 10.0
}

-- Drug sell locations (NPC positions)
Config.SellLocations = {
    {
        coords = vector3(100.2, -1280.5, 29.4),
        heading = 90.0,
        npcModel = "a_m_m_business_1",
        range = 3.0,
        label = "Street Seller #1"
    },
    {
        coords = vector3(200.1, -1350.2, 29.4),
        heading = 180.0,
        npcModel = "a_f_m_business_2",
        range = 3.0,
        label = "Street Seller #2"
    },
    {
        coords = vector3(350.5, -1500.8, 29.4),
        heading = 270.0,
        npcModel = "a_m_m_business_2",
        range = 3.0,
        label = "Street Seller #3"
    },
    {
        coords = vector3(500.3, -1600.1, 29.4),
        heading = 45.0,
        npcModel = "a_f_y_business_1",
        range = 3.0,
        label = "Street Seller #4"
    }
}

-- Drug crafting/production location
Config.CraftingLocation = {
    coords = vector3(350.5, -950.3, 29.4),
    heading = 0.0,
    range = 2.0
}

-- Drug prices and details
Config.Drugs = {
    weed = {
        label = "Weed",
        price = 150,
        police_alert_chance = 0.15, -- 15% chance
        max_carry = 50
    },
    cocaine = {
        label = "Cocaine",
        price = 300,
        police_alert_chance = 0.25, -- 25% chance
        max_carry = 30
    }
}

-- Police dispatch settings
Config.PoliceAlert = {
    enabled = true,
    job = "police",
    minOfficersNeeded = 1
}

-- Blip settings
Config.BlipSettings = {
    startLocation = {color = 1, sprite = 227, scale = 0.8}, -- Red
    sellLocation = {color = 2, sprite = 227, scale = 0.6}, -- Green
    craftingLocation = {color = 27, sprite = 227, scale = 0.8} -- Blue
}

-- Recipes for drug crafting (optional)
Config.CraftingRecipes = {
    {
        name = "weed",
        label = "Weed Bag",
        ingredients = {
            {item = "weed_plant", amount = 2}
        },
        duration = 5000, -- 5 seconds
        output = 1
    },
    {
        name = "cocaine",
        label = "Cocaine",
        ingredients = {
            {item = "coca_leaves", amount = 3},
            {item = "chemical", amount = 1}
        },
        duration = 8000, -- 8 seconds
        output = 1
    }
}