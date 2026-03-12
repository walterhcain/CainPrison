local QBCore = exports['qb-core']:GetCoreObject()

local function GetStashItems(stashId)
	local items = {}
	local result = MySQL.scalar.await('SELECT items FROM stashitems WHERE stash = ?', {stashId})
	if not result then return items end

	local stashItems = json.decode(result)
	if not stashItems then return items end

	for _, item in pairs(stashItems) do
		local itemInfo = QBCore.Shared.Items[item.name:lower()]
		if itemInfo then
			items[item.slot] = {
				name = itemInfo["name"],
				amount = tonumber(item.amount),
				info = item.info or "",
				label = itemInfo["label"],
				description = itemInfo["description"] or "",
				weight = itemInfo["weight"],
				type = itemInfo["type"],
				unique = itemInfo["unique"],
				useable = itemInfo["useable"],
				image = itemInfo["image"],
				slot = item.slot,
				price = item.price,
			}
		end
	end
	return items
end

RegisterNetEvent('cain-prison:server:smuggleItems', function(data)
    local src = source
    local Player = QBCore.Functions.GetPlayer(tonumber(src))
    
    local sourceStash = "pdeaddrop_"..Player.PlayerData.citizenid
	local endStash = "smuggledstash_"..data.name
    
    local items = GetStashItems(sourceStash)
    
    for _, item in pairs(items) do
        TriggerEvent('qb-inventory:server:RemoveFromPlayerStash', sourceStash, item.slot, item.name, item.amount)
        TriggerEvent('qb-inventory:server:addItemToPlayerStash', endStash, item.name, item.amount, Config.slots)
    end
    Player.Functions.RemoveItem("cash", data.amount)
    --TriggerEvent('qb-inventory:server:clearStash', sourceStash)
    
end)

RegisterNetEvent('cain-prison:server:setSmugglerMenu', function(price)
    local src = source
    --setup qb-menu
	--Take Money
	--Send items
	--Clear smugglebox
	local players = GetPlayers()
    local jailed = {}
	for k,v in pairs(players) do
        local i = tonumber(v)
		--local play = QBCore.Players[tonumber(v)]
        if QBCore.Players[i].PlayerData.metadata["injail"] > 0 then
            table.insert(jailed, i)
        end
    end
	local prisList = {}
    prisList[#prisList + 1] = { -- create non-clickable header button
        header = 'Prisoner List',
        icon = "fa-solid fa-store",
        isMenuHeader = true,
    }
    prisList[#prisList + 1] = { -- create non-clickable header button
        header = 'Smuggling Cost: $'..tostring(price),
        icon = 'fa-solid fa-dollar-sign',
        isMenuHeader = true,
    }
    for _,v2 in pairs(jailed) do -- loop through our table
        --local play = QBCore.Players[v2]
        prisList[#prisList + 1] = { -- insert data from our loop into the menu
            --header = "Prisoner "..v.PlayerData.charinfo.firstname.." "..v.PlayerData.charinfo.lastname,
            header = "Prisoner #"..tostring(v2),
            icon = "fa-solid fa-handcuffs",
            params = {
                event = 'cain-prison:client:smuggleItems', -- event name
                args = {
                    --name = v.PlayerData.citizenid, -- value we want to pass
                    name = QBCore.Players[v2].PlayerData.citizenid,
                    amount = price,
                }
            }
        }
    end
    prisList[#prisList + 1] = { -- create non-clickable header button
        header = 'Close',
        icon = 'fa-solid fa-xmark',
        isMenuHeader = false,
    }
    TriggerClientEvent('cain-prison:client:showSmugglerList', src, prisList)
end)

RegisterNetEvent('cain-prison:server:getStashItems', function(stashId)
    local src = source
    local items = GetStashItems(stashId)
    local count = 0
    local blisted  = ""
    for k,v in pairs(items) do 
        count = count + v.amount
        if QBCore.Shared.Items[v.name].type == "weapon" then
            blisted = v.name
        end
    end
    if #items == 0 then
        TriggerClientEvent('cain-prison:client:setupShopSmuggler', src, false, count, blisted)
    else
        TriggerClientEvent('cain-prison:client:setupShopSmuggler', src, true, count, blisted)
    end
end)

--Event to call to add to commissary fund
RegisterNetEvent('cain-prison:server:setCommissary', function(citizenid, num)
    MySQL.update.await('UPDATE cain_prison SET commissary = ? WHERE citizenid = ?', {num, citizenid})
end)

RegisterNetEvent('cain-prison:server:addToCommissary', function(citizenid, num)
    MySQL.update.await('UPDATE `cain_prison` SET `commissary` = commissary + ? WHERE `citizenid` = ?', {num, citizenid})
end)

RegisterNetEvent('cain-prison:server:removeFromCommissary', function(citizenid, num)
    MySQL.update.await('UPDATE `cain_prison` SET `commissary` = commissary - ? WHERE `citizenid` = ?', {num, citizenid})
end)

QBCore.Functions.CreateCallback('cain-prison:server:isInit', function(_, cb, citizenid)
    local response = MySQL.prepare.await('SELECT `citizenid` FROM `cain_prison` WHERE `citizenid` = ?', {citizenid} )
    
    cb(response)
end)

QBCore.Functions.CreateCallback('cain-prison:server:GetCommissary', function(_, cb, citizenid)
    local response = MySQL.prepare.await('SELECT `commissary` FROM `cain_prison` WHERE `citizenid` = ?', { citizenid })
    if response then
        print(response)
    else
        print("no")
    end
    cb(response)
end)

RegisterServerEvent('cain-prison:server:InitializePlayer', function(citizenid)
    MySQL.update.await('INSERT INTO `cain_prison` (`citizenid`) VALUES (?);', {citizenid})
end)

RegisterNetEvent('cain-prison:server:startCommissary', function()
    local src = source
    local xPlayer = QBCore.Functions.GetPlayer(src)
    local bank = xPlayer.PlayerData.money['bank']
    local cash
    if bank - Config.CommissaryAmount >= 0 then
        cash = xPlayer.Functions.RemoveMoney('bank', tonumber(Config.CommissaryAmount), 'banking-quick-withdraw')
        if cash then
            --Add to commissary amount
            TriggerEvent('cain-prison:server:setCommissary', xPlayer.PlayerData.citizenid, cash)
        else
            TriggerEvent('cain-prison:server:setCommissary', xPlayer.PlayerData.citizenid, 0)
        end
    else
        cash = xPlayer.Functions.RemoveMoney('bank', tonumber(bank), 'banking-quick-withdraw')
        if cash then
            --Add to commissary Amount
            TriggerEvent('cain-prison:server:setCommissary', xPlayer.PlayerData.citizenid, cash)
        else
            TriggerEvent('cain-prison:server:setCommissary', xPlayer.PlayerData.citizenid, 0)
        end
    end
    if cash then
        QBCore.Functions.Notify(src, "Commissary Fund: "..tostring(cash), "success")
    else 
        QBCore.Functions.Notify(src, "Commissary Fund: "..tostring(0), "success")
    end
end)