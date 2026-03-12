local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = QBCore.Functions.GetPlayerData()
local canteen_ped = 0
local prisonsmuggler_ped = 0
local smugglerShopkeeper = 0
local inJail = true
local shopSpawned = false
local isSmuggling = false

local function createBlips()

        local StoreBlip = AddBlipForCoord(Config.Locations["247supermarket0"]["coords"]["x"], Config.Locations["247supermarket0"]["coords"]["y"], Config.Locations["247supermarket0"]["coords"]["z"])
        SetBlipSprite(StoreBlip, Config.Locations["247supermarket0"]["blipsprite"])
        SetBlipScale(StoreBlip, Config.Locations["247supermarket0"]["blipscale"])
        SetBlipDisplay(StoreBlip, 4)
        SetBlipColour(StoreBlip, Config.Locations["247supermarket0"]["blipcolor"])
        SetBlipAsShortRange(StoreBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentSubstringPlayerName(Config.Locations["247supermarket0"]["label"])
        EndTextCommandSetBlipName(StoreBlip)
        
end

local function spawnSmugglerBox()
	
	local jobtype = QBCore.Functions.GetPlayerData().job.type

	exports['qb-target']:AddBoxZone("smugglerBox", vector3(Config.SmugglerBox.x, Config.SmugglerBox.y, Config.SmugglerBox.z-0.55), 0.70, 0.65, { 
		name = "smugglerBox", 
		heading = Config.SmugglerBox.w, 
		debugPoly = false,
		minZ = Config.SmugglerBox.z-0.55 - 0.25, 
		maxZ = Config.SmugglerBox.z-0.55 + 0.25
	  }, {
		options = {
		  {
			label = 'Open',
			icon = 'fas fa-hand-holding-dollar',
			action = function(entity)
				TriggerEvent('cain-prison:client:openSmugglerBox')
			end,
			canInteract = function()
				if jobtype == "leo" then
					return false
				end
				return true
			end,
		  }
		},
		distance = 5.0,
	  })
	--end
end

local function openShop(shop, data)
    QBCore.Functions.TriggerCallback('qb-shops:server:SetShopInv', function(shopInvJson)
        local function SetupItems(checkLicense)
            local products =  Config.Locations[shop].products
            local items = {}
            local curJob
            local curGang
            shopInvJson = json.decode(shopInvJson)
            if Config.UseTruckerJob and next(shopInvJson) and shopInvJson[shop] then
                if next(shopInvJson) then
                    for k, v in pairs(shopInvJson[shop].products) do
                        products[k].amount = v.amount
                    end
                else print('No shop inventory found -- defaults enabled') end
            end
            for i = 1, #products do
            curJob = products[i].requiredJob
            curGang = products[i].requiredGang
            if curJob then goto jobCheck end
            if curGang then goto gangCheck end
            if checkLicense then goto licenseCheck end
            items[#items + 1] = products[i]
            goto nextIteration
            :: jobCheck ::
            for i2 = 1, #curJob do
                if PlayerData.job.name == curJob[i2] then
                    items[#items + 1] = products[i]
                end
            end
            goto nextIteration
            :: gangCheck ::
            for i2 = 1, #curGang do
                if PlayerData.gang.name == curGang[i2] then
                    items[#items + 1] = products[i]
                end
            end
            goto nextIteration
            :: licenseCheck ::
            if not products[i].requiresLicense then
                items[#items + 1] = products[i]
            end
            :: nextIteration ::
            end
            return items
        end
        TriggerServerEvent('qb-shops:server:SetShopList')
        local ShopItems = {}
        ShopItems.items = {}
        ShopItems.label = data["label"]
        
        ShopItems.items = SetupItems()
        

        for k in pairs(ShopItems.items) do
            ShopItems.items[k].slot = k
        end
        TriggerServerEvent("inventory:server:OpenInventory", "shop", "Itemshop_" .. shop, ShopItems)
    end)
end

local function spawnSmugglerShop()
    if shopSpawned == true then return end
	local newHead = Config.Locations["247supermarket0"]["coords"].w
	local coords3 = vector3(Config.Locations["247supermarket0"]["coords"].x, Config.Locations["247supermarket0"]["coords"].y, Config.Locations["247supermarket0"]["coords"].z)
	Citizen.CreateThread(function()
		local ped = PlayerPedId()
		exports['rep-talkNPC']:CreateNPC({
			npc = Config.Locations["247supermarket0"]["ped"],
			coords = Config.Locations["247supermarket0"]["coords"],
			heading = Config.Locations["247supermarket0"]["coords"].w,
			name = "Jimantha the Shopkeeper",
			animName = "mini@strip_club@idles@bouncer@base",
			animDist = "base",
			tag = "Store Clerk Level 1",
			color = "#339A00",
			startMSG = 'Hello, how can I help you today?'
		}, {
			[1] = {
				label = "What do you offer?",
				shouldClose = false,
				action = function()
					TriggerServerEvent('cain-prison:server:getStashItems', "pdeaddrop_"..QBCore.Functions.GetPlayerData().citizenid)
				end
			},
			[2] = {
				label = "See you later!",
				shouldClose = true,
				action = function()
				end
			},
		})
	end)

	shopSpawned = true
end

RegisterNetEvent('cain-prison:client:smuggleItems', function(data)
	TriggerServerEvent('cain-prison:server:smuggleItems', data)
end)

RegisterNetEvent('cain-prison:client:showSmugglerList', function(prisList)
	exports['qb-menu']:openMenu(prisList)
end)

RegisterNetEvent('cain-prison:client:setupShopSmuggler', function(canInteract2, amount, blisted)
	local jobtype = QBCore.Functions.GetPlayerData().job.type
	if canInteract2 and jobtype ~= "leo" then 
		exports['rep-talkNPC']:changeDialog("We have a variety of goods to buy. On the other hand, for a fee, if you put items in the box in the back, I can smuggle them to a friend of your's in prison.", {
			[1] = {
				label = "Let me see the shop.",
				shouldClose = true,
				action = function()
					openShop("247supermarket0", Config.Locations["247supermarket0"])
					TriggerEvent('rep-talkNPC:client:close')
				end
			},
			[2] = {
				label = "I need to get some items to a friend in prison.",
				shouldClose = false,
				action = function()
					if blisted == "" then
					exports['rep-talkNPC']:changeDialog("The price to smuggle those items would be $"..amount*Config.PricePerItem..". are you okay with that?", {
						[1] = {
							label = "Yes, that's fine.",
							shouldClose = false,
							action = function()
								--Check for money
								if QBCore.Functions.HasItem("cash", amount*Config.PricePerItem) then 
									exports['rep-talkNPC']:changeDialog("My sources gave me a list of prisoners. Let me show you. Just let me know who your friend is.", {
										[1] = {
											label = "Show me the list.",
											shouldClose = true,
											action = function()
												TriggerServerEvent('cain-prison:server:setSmugglerMenu', amount*Config.PricePerItem)
												TriggerEvent('rep-talkNPC:client:close')
											end
										},
										[2] = {
											label = "I'll come back later.",
											shouldClose = true,
											action = function()
											end
										},
									})
								else
									exports['rep-talkNPC']:changeDialog("Looks like you don't have the money. This is a cash business...", {
										[1] = {
											label = "I'll come back when I have the money.",
											shouldClose = true,
											action = function()
											end
										},
									})
								end
							end
						},
						[2] = {
							label = "I'll be back with the money.",
							shouldClose = true,
							action = function()
							end
						}
					})
				else
					exports['rep-talkNPC']:changeDialog("We can't smuggle certain things into the prison. You'll have to take the "..QBCore.Shared.Items[blisted].label.." out of the box before we finish our business.", {
						[1] = {
							label = "Alright.",
							shouldClose = true,
							action = function()
							end
						},
						[2] = {
							label = "See you later!",
							shouldClose = true,
							action = function()
							end
						}
					})
				end
				end
			},
			[3] = {
				label = "See you later!",
				shouldClose = true,
				action = function()
				end
			}
		})
	else
		exports['rep-talkNPC']:changeDialog("We have a variety of goods to buy.", {
			[1] = {
				label = "Let me see the shop.",
				shouldClose = true,
				action = function()
					openShop("247supermarket0", Config.Locations["247supermarket0"])
					TriggerEvent('rep-talkNPC:client:close')
				end
			},
			[2] = {
				label = "See you later!",
				shouldClose = true,
				action = function()
				end
			}
		})

	end
end)

RegisterCommand('spawnSmuggleBox', function()
	spawnSmugglerBox()
end)



AddEventHandler('prison:server:CheckChance', function()
    local loadedID = QBCore.Functions.GetPlayerData().citizenid
    local added = math.random(1,2)
    TriggerServerEvent('cain-prison:server:addToCommissary', loadedID, added)
end)

RegisterNetEvent('cain-prison:client:buyCommissary', function(data)
	local loadedID = QBCore.Functions.GetPlayerData().citizenid
	QBCore.Functions.TriggerCallback('cain-prison:server:GetCommissary', function(cb)
		local commissary = tonumber(cb)
		if data.label == Config.CanteenItems[1].name then
			if commissary-Config.CanteenItems[1].price >= 0 then
				--Remove Money`
				TriggerServerEvent('cain-prison:server:removeFromCommissary', loadedID, Config.CanteenItems[1].price)
				--Give Item
				TriggerServerEvent('cain-survival:server:AddItem',data.label, 1)
				--Show ItemBox
				TriggerEvent('inventory:client:ItemBox', QBCore.Shared.Items[data.label], "add")
			else
				--Notify
				QBCore.Functions.Notify('Not enough money in commissary', 'error')
			end
	
		elseif data.label == Config.CanteenItems[2].name then
			if commissary-Config.CanteenItems[2].price >= 0 then
				--Remove Money`
				TriggerServerEvent('cain-prison:server:removeFromCommissary', loadedID, Config.CanteenItems[2].price)
				--Give Item
				TriggerServerEvent('cain-survival:server:AddItem',data.label, 1)
				--Show ItemBox
				TriggerEvent('inventory:client:ItemBox', QBCore.Shared.Items[data.label], "add")
			else
				--Notify
				QBCore.Functions.Notify('Not enough money in commissary', 'error')
			end
		elseif data.label == Config.CanteenItems[3].name then
			if commissary-Config.CanteenItems[3].price >= 0 then
				--Remove Money`
				TriggerServerEvent('cain-prison:server:removeFromCommissary', loadedID, Config.CanteenItems[3].price)
				--Give Item
				TriggerServerEvent('cain-survival:server:AddItem',data.label, 1)
				--Show ItemBox
				TriggerEvent('inventory:client:ItemBox', QBCore.Shared.Items[data.label], "add")
			else
				--Notify
				QBCore.Functions.Notify('Not enough money in commissary', 'error')
			end
		else
			print('Contact devs about this.')
		end
	end, loadedID)
end)

RegisterNetEvent('cain-prison:client:commissary', function()
	--GET FUNDS
	local loadedID = QBCore.Functions.GetPlayerData().citizenid
	QBCore.Functions.TriggerCallback('cain-prison:server:GetCommissary', function(cb)
		local commissary = tonumber(cb)
		exports['qb-menu']:openMenu({
        	{
            	header = 'Commissary Shop',
            	icon = "fa-solid fa-store",
            	isMenuHeader = true, -- Set to true to make a nonclickable title
        	},
			{
            	header = 'Funds: '..tostring(commissary),
            	icon = 'fa-solid fa-dollar-sign',
            	isMenuHeader = true, -- Set to true to make a nonclickable title
        	},
        	{
            	header = QBCore.Shared.Items[Config.CanteenItems[1].name].label,
            	txt = 'Price: '..tostring(Config.CanteenItems[1].price),
            	icon = Config.CanteenItems[1].icon,
            	params = {
                	event = 'cain-prison:client:buyCommissary',
                	args = {
						label = Config.CanteenItems[1].name,
						num = Config.CanteenItems[1].price
					}
            	}
        	},  
        	{
            	header = QBCore.Shared.Items[Config.CanteenItems[2].name].label,
            	txt = 'Price: '..tostring(Config.CanteenItems[2].price),
            	icon = Config.CanteenItems[2].icon,
            	params = {
                	event = 'cain-prison:client:buyCommissary',
                	args = {
						label = Config.CanteenItems[2].name,
						num = Config.CanteenItems[2].price
					}
            	}
        	}, 
        	{
            	header = QBCore.Shared.Items[Config.CanteenItems[3].name].label,
            	txt = 'Price: '..tostring(Config.CanteenItems[3].price),
            	icon = Config.CanteenItems[3].icon,
            	params = {
                	event = 'cain-prison:client:buyCommissary',
                	args = {
						label = Config.CanteenItems[3].name,
						num = Config.CanteenItems[3].price
					}
            	}
        	}, 
    	})
	end, loadedID)
end)

RegisterNetEvent('cain-prison:client:openSmugglerBox', function()
	TriggerServerEvent("inventory:server:OpenInventory", "stash", "pdeaddrop_"..QBCore.Functions.GetPlayerData().citizenid,{maxweight = Config.maxweight, slots = 4})
    TriggerEvent("inventory:client:SetCurrentStash", "pdeaddrop_"..QBCore.Functions.GetPlayerData().citizenid,{maxweight = Config.maxweight, slots = Config.slots})
end)

RegisterNetEvent('cain-prison:client:openSmuggled', function()
	TriggerServerEvent("inventory:server:OpenInventory", "stash", "smuggledstash_"..QBCore.Functions.GetPlayerData().citizenid,{maxweight = Config.maxweight, slots = Config.slots})
    TriggerEvent("inventory:client:SetCurrentStash", "smuggledstash_"..QBCore.Functions.GetPlayerData().citizenid,{maxweight = Config.maxweight, slots = Config.slots})
end)

local function spawnSmuggler()
	while not HasAnimDictLoaded(Config.PrisonSmuggler.animDict)  do -- Wait for the animation to load.
		RequestAnimDict(Config.PrisonSmuggler.animDict)
		Wait(100)
	end

	
	TaskPlayAnim(prisonsmuggler_ped, Config.PrisonSmuggler.animDict, Config.PrisonSmuggler.animName, 3.0, 3.0, -1, 1, 0, 0, 0, 0)
    SetPedKeepTask(prisonsmuggler_ped, true)
    FreezeEntityPosition(prisonsmuggler_ped, true)
	SetEntityInvincible(prisonsmuggler_ped, true)
	SetBlockingOfNonTemporaryEvents(prisonsmuggler_ped, true)
	TaskLookAtEntity(prisonsmuggler_ped, PlayerPedId(), -1, 2048, 3)

	exports['qb-target']:AddTargetEntity(prisonsmuggler_ped, {
		options = {
			{
				type = "client",
				event = 'cain-prison:client:openSmuggled',
				icon = 'fas fa-clipboard',
				label = "Smuggler",
				canInteract = function()
					return inJail
				end
			}
		},
		distance = 2.0,
	})
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
	local loadedID = QBCore.Functions.GetPlayerData().citizenid
    QBCore.Functions.TriggerCallback('cain-prison:server:isInit', function(cb)
        if cb ~= nil then
            TriggerServerEvent('cain-prison:server:InitializePlayer', loadedID)
        end
    end, loadedID)
    if DoesEntityExist(canteen_ped) then return end

    local pedModel = "s_m_m_armoured_01"

	RequestModel(pedModel)
	while not HasModelLoaded(pedModel) do
		Wait(0)
	end

    canteen_ped = CreatePed(0, pedModel, Config.Locations["shop"].coords.x, Config.Locations["shop"].coords.y, Config.Locations["shop"].coords.z, Config.Locations["shop"].coords.w, false, true)
	FreezeEntityPosition(canteen_ped, true)
	SetEntityInvincible(canteen_ped, true)
	SetBlockingOfNonTemporaryEvents(canteen_ped, true)
	TaskStartScenarioInPlace(canteen_ped, 'WORLD_HUMAN_CLIPBOARD', 0, true)
	exports['qb-target']:AddTargetEntity(canteen_ped, {
		options = {
			{
				type = "client",
				event = "cain-prison:client:commissary",
				icon = 'fas fa-clipboard',
				label = "Commissary",
				canInteract = function()
					return inJail
				end
			}
		},
		distance = 5.0,
	})
	RequestModel(Config.PrisonSmuggler.model)
	while not HasModelLoaded(Config.PrisonSmuggler.model) do
		Wait(0)
	end
	prisonsmuggler_ped = CreatePed(0, Config.PrisonSmuggler.model, Config.PrisonSmuggler.coords.x, Config.PrisonSmuggler.coords.y, Config.PrisonSmuggler.coords.z, Config.PrisonSmuggler.coords.w, false, true)
	spawnSmuggler()
	spawnSmugglerShop()
	spawnSmugglerBox()
    createBlips()
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end

	if DoesEntityExist(canteen_ped) then return end

	local pedModel = "s_m_m_armoured_01"

	RequestModel(pedModel)
	while not HasModelLoaded(pedModel) do
		Wait(0)
	end

	canteen_ped = CreatePed(0, pedModel, Config.Locations["shop"].coords.x, Config.Locations["shop"].coords.y, Config.Locations["shop"].coords.z, Config.Locations["shop"].coords.w, false, true)
	FreezeEntityPosition(canteen_ped, true)
	SetEntityInvincible(canteen_ped, true)
	SetBlockingOfNonTemporaryEvents(canteen_ped, true)
	TaskStartScenarioInPlace(canteen_ped, 'WORLD_HUMAN_CLIPBOARD', 0, true)

	if not Config.UseTarget then return end


	exports['qb-target']:AddTargetEntity(canteen_ped, {
		options = {
			{
				type = "client",
				event = "cain-prison:client:commissary",
				icon = 'fas fa-clipboard',
				label = 'Commissary',
				canInteract = function()
					return inJail
				end
			}
		},
		distance = 5.0,
	})

	if DoesEntityExist(prisonsmuggler_ped) then return end
	RequestModel(Config.PrisonSmuggler.model)
	while not HasModelLoaded(Config.PrisonSmuggler.model) do
		Wait(0)
	end
	prisonsmuggler_ped = CreatePed(0, Config.PrisonSmuggler.model, Config.PrisonSmuggler.coords.x, Config.PrisonSmuggler.coords.y, Config.PrisonSmuggler.coords.z, Config.PrisonSmuggler.coords.w, false, true)
	spawnSmuggler()
	spawnSmugglerShop()
	spawnSmugglerBox()
	createBlips()
end)


--[[
RegisterCommand('spawnsmuggler', function()
	RequestModel(Config.PrisonSmuggler.model)
	while not HasModelLoaded(Config.PrisonSmuggler.model) do
		Wait(0)
	end
	prisonsmuggler_ped = CreatePed(0, Config.PrisonSmuggler.model, Config.PrisonSmuggler.coords.x, Config.PrisonSmuggler.coords.y, Config.PrisonSmuggler.coords.z, Config.PrisonSmuggler.coords.w, false, true)
	spawnSmuggler()
end)
]]