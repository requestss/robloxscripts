-- // Load Rayfield
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- // Create Window
local Window = Rayfield:CreateWindow({
    Name = "Crypto Automation",
    LoadingTitle = "Crypto UI",
    LoadingSubtitle = "by the goat",
    ConfigurationSaving = { Enabled = false }
})

-- Tabs
local ClaimTab = Window:CreateTab("Auto Claim", 4483362458)
local SellTab = Window:CreateTab("Auto Sell", 4483362458)
local MachineTab = Window:CreateTab("Auto Machines", 4483362458)
local MiscTab = Window:CreateTab("Misc", 4483362458)

-- === SERVICES ===
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

-- === LOG FUNCTION ===
local function log(msg)
    print("[CryptoAutomation] " .. msg)
end

-- === UUID CACHE / AUTO CLAIM ===
local uuids = {}

local function refreshUUIDs()
    table.clear(uuids)
    local serverFolder = workspace:FindFirstChild("Bases")
        and workspace.Bases:FindFirstChild("Base3")
        and workspace.Bases.Base3:FindFirstChild("Machines")
        and workspace.Bases.Base3.Machines:FindFirstChild("Server")
    if not serverFolder then
        warn("[CryptoAutomation] ⚠️ Could not find Server folder!")
        return
    end
    for _, obj in ipairs(serverFolder:GetChildren()) do
        if obj:IsA("ObjectValue") then
            table.insert(uuids, obj.Name)
        end
    end
    Rayfield:Notify({
        Title = "UUIDs Refreshed",
        Content = "Found " .. tostring(#uuids) .. " computers.",
        Duration = 4
    })
end

local function claimAll()
    if #uuids == 0 then
        Rayfield:Notify({
            Title = "Error",
            Content = "No UUIDs found. Try refreshing.",
            Duration = 3
        })
        return
    end
    for _, id in ipairs(uuids) do
        local success, err = pcall(function()
            ReplicatedStorage.Remotes.Events.ClaimCrypto:FireServer(id)
        end)
        if not success then
            warn("[CryptoAutomation] Claim error for " .. tostring(id) .. ": " .. tostring(err))
        end
        task.wait(0.1)
    end
    Rayfield:Notify({
        Title = "Success",
        Content = "Claimed from " .. tostring(#uuids) .. " machines!",
        Duration = 3
    })
end

local autoClaimEnabled = false
local autoClaimCooldown = 5

ClaimTab:CreateToggle({
    Name = "Enable Auto Claim",
    CurrentValue = false,
    Flag = "AutoClaim",
    Callback = function(Value)
        autoClaimEnabled = Value
        if Value then
            task.spawn(function()
                while autoClaimEnabled do
                    claimAll()
                    task.wait(autoClaimCooldown)
                end
            end)
        end
    end
})

ClaimTab:CreateSlider({
    Name = "Claim Cooldown (seconds)",
    Range = {1, 60},
    Increment = 1,
    Suffix = "s",
    CurrentValue = autoClaimCooldown,
    Flag = "ClaimCooldown",
    Callback = function(Value)
        autoClaimCooldown = Value
    end
})

-- === AUTO SELL ===
local autoSellEnabled = false
local autoSellCooldown = 5

local function sellAll()
    local success, err = pcall(function()
        ReplicatedStorage.Remotes.Events.SellCrypto:FireServer("All")
    end)
    if success then
        Rayfield:Notify({
            Title = "Sold!",
            Content = "All crypto sold successfully.",
            Duration = 3
        })
    else
        warn("[CryptoAutomation] Sell error: " .. tostring(err))
    end
end

SellTab:CreateToggle({
    Name = "Enable Auto Sell",
    CurrentValue = false,
    Flag = "AutoSell",
    Callback = function(Value)
        autoSellEnabled = Value
        if Value then
            task.spawn(function()
                while autoSellEnabled do
                    sellAll()
                    task.wait(autoSellCooldown)
                end
            end)
        end
    end
})

SellTab:CreateSlider({
    Name = "Sell Cooldown (seconds)",
    Range = {1, 60},
    Increment = 1,
    Suffix = "s",
    CurrentValue = autoSellCooldown,
    Flag = "SellCooldown",
    Callback = function(Value)
        autoSellCooldown = Value
    end
})

-- === MISC BUTTONS ===
MiscTab:CreateButton({
    Name = "🔄 Refresh UUIDs",
    Callback = refreshUUIDs
})
MiscTab:CreateButton({
    Name = "💰 Claim All Machines",
    Callback = claimAll
})
MiscTab:CreateButton({
    Name = "💸 Sell All Crypto",
    Callback = sellAll
})

-- === AUTO MACHINE PURCHASE (COMPUTERS) ===
local autoBuyEnabled = false

local function autoBuyComputers()
    local remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Events")
    while autoBuyEnabled do
        for i = 10, 15 do
            local args = { [1] = "Machine_" .. i }
            local success, err = pcall(function()
                remotes:WaitForChild("PurchaseMachine"):FireServer(unpack(args))
            end)
            if success then
                print("[AutoBuy] Purchased Machine_" .. i)
            else
                warn("[AutoBuy] Failed to purchase Machine_" .. i .. ": " .. tostring(err))
            end
            task.wait(1)
        end
        task.wait(60)
    end
end

MachineTab:CreateToggle({
    Name = "Auto Buy Computers (Machine_10–Machine_15)",
    CurrentValue = false,
    Flag = "AutoBuyComputers",
    Callback = function(state)
        autoBuyEnabled = state
        if state then
            Rayfield:Notify({
                Title = "Auto Buy Computers",
                Content = "Auto purchasing started!",
                Duration = 3
            })
            task.spawn(autoBuyComputers)
        else
            Rayfield:Notify({
                Title = "Auto Buy Computers",
                Content = "Auto purchasing stopped.",
                Duration = 3
            })
        end
    end
})

task.spawn(function()
	while true do
		refreshUUIDs()
		task.wait(10)
	end
end)

-- === AUTO BOX PURCHASE ===
task.spawn(function()
    while task.wait(3) do
        pcall(function()
            ReplicatedStorage:WaitForChild("Remotes").PurchaseBox:InvokeServer(workspace:FindFirstChild("Diamond"))
        end)
    end
end)

-- === INITIALIZE ===
refreshUUIDs()
log("🟢 Crypto Automation UI fully loaded.")
