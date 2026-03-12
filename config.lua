Config = Config or {}

Config.UseTarget = true
Config.UseTruckerJob = false
Config.slots = 24
Config.maxweight = 10000000

Config.CommissaryAmount = 100

Config.SmugglerBox = vector4(29.58, -1341.41, 29.30, 89.90)
Config.PricePerItem = 1500

Config.SmuggleBlacklist = {
    "weapon_pistol",

}


Config.Products = {
    ["normal"] = {
        [1] = {
            name = "tosti",
            price = 2,
            amount = 5,
            info = {},
            type = "item",
            slot = 1,
        },
        [2] = {
            name = "water_bottle",
            price = 2,
            amount = 5,
            info = {},
            type = "item",
            slot = 2,
        },
        [3] = {
            name = "kurkakola",
            price = 2,
            amount = 5,
            info = {},
            type = "item",
            slot = 3,
        },
        [4] = {
            name = "twerks_candy",
            price = 2,
            amount = 5,
            info = {},
            type = "item",
            slot = 4,
        },
        [5] = {
            name = "snikkel_candy",
            price = 2,
            amount = 5,
            info = {},
            type = "item",
            slot = 5,
        },
        [6] = {
            name = "sandwich",
            price = 2,
            amount = 5,
            info = {},
            type = "item",
            slot = 6,
        },
        [7] = {
            name = "beer",
            price = 7,
            amount = 10,
            info = {},
            type = "item",
            slot = 7,
        },
        [8] = {
            name = "bandage",
            price = 100,
            amount = 10,
            info = {},
            type = "item",
            slot = 8,
        },
        [9] = {
            name = "lighter",
            price = 2,
            amount = 5,
            info = {},
            type = "item",
            slot = 9,
        },
        [10] = {
            name = "ocb_paper",
            price = 2,
            amount = 5,
            info = {},
            type = "item",
            slot = 10,
        },
        [11] = {
            name = "redw",
            price = 15,
            amount = 20,
            info = {},
            type = "item",
            slot = 11,
        },
        [12] = {
            name = "marlboro",
            price = 20,
            amount = 20,
            info = {},
            type = "item",
            slot = 12,
        },
    },
}

Config.Locations = {
    ["shop"] = {
        coords = vector4(1783.18, 2560.77, 44.67, 180.43)
    },
    ["247supermarket0"] = {
        ["label"] = "24/7 Supermarket",
        ["coords"] = vector4(24.48, -1346.28, 28.5, 273.95),
        ["ped"] = 'mp_m_shopkeep_01',
        ["scenario"] = "WORLD_HUMAN_STAND_MOBILE",
        ["radius"] = 1.5,
        ["targetIcon"] = "fas fa-shopping-basket",
        ["targetLabel"] = "Speak to Shopkeeper",
        ["products"] = Config.Products["normal"],
        ["showblip"] = true,
        ["blipsprite"] = 52,
        ["blipscale"] = 0.6,
        ["blipcolor"] = 0,
        ["delivery"] = vector4(31.46, -1340.93, 29.5, 273.13)
    },
}

Config.PrisonSmuggler = {
    coords = vector4(1754.42, 2494.20, 50.55, 298.37), --52.02
    animDict ="timetable@ron@ig_5_p3" ,
    animName = "ig_5_p3_base",
    model = 'u_m_y_prisoner_01',
}

Config.CanteenItems = {
    --Food
    [1] = {
        name = "sandwich",
        price = 8,
        icon = "fa-solid fa-burger",
    },

    --Beverage
    [2] = {
        name = "water_bottle",
        price = 8,
        icon = "fa-solid fa-bottle-water",
    },
    --Other
    [3] = {
        name = "marlborocig",
        price = 5,
        icon = "fa-solid fa-cart-shopping"
    }
}

