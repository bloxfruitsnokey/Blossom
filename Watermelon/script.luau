loadstring(game:HttpGet("https://raw.githubusercontent.com/scriptpastebin/Blox-Fruits/refs/heads/main/core.luau"))()

local Blossom = loadstring(game:HttpGet("https://raw.githubusercontent.com/bloxfruitsnokey/Blossom/refs/heads/main/Watermelon/ui.luau"))()

local Window = Blossom.new({
    Title = "Watermelon",
    Script = "blox-fruits.lua",
    Build = "Blossom UI",
    MenuKey = Enum.KeyCode.LeftControl,
    Theme = "Blossom",
    Size = Vector2.new(586, 620)
})

local BlossomUserScale = Instance.new("UIScale")
BlossomUserScale.Scale = 1
BlossomUserScale.Parent = Window.Holder

local Tabs = {
    Info = Window:Tab({Name = "Info And Status", Icon = "info"}),
    Main = Window:Tab({Name = "Farming", Icon = "target"}),
    Settings = Window:Tab({Name = "Setting", Icon = "settings"}),
    Fish = Window:Tab({Name = "Fishing", Icon = "fish"}),
    Quests = Window:Tab({Name = "Quest And Item", Icon = "scroll"}),
    SeaEvent = nil,
    Prehistoric = nil,
    Race = nil,
    Esp = nil,
    Raids = nil,
    Combat = nil,
    Travel = nil,
    Shop = nil,
    Misc = nil
}
Window:Category("Events & Progress")
Tabs.SeaEvent = Window:Tab({Name = "Sea Event", Icon = "waves"})
Tabs.Prehistoric = Window:Tab({Name = "Volcano Event", Icon = "tent"})
Tabs.Race = Window:Tab({Name = "Mirage And Race", Icon = "sparkles"})
Tabs.Esp = Window:Tab({Name = "Stats And Esp", Icon = "eye"})
Tabs.Raids = Window:Tab({Name = "Fruit And Raid", Icon = "swords"})
Window:Category("Player & Other")
Tabs.Combat = Window:Tab({Name = "Local Player", Icon = "user"})
Tabs.Travel = Window:Tab({Name = "Teleport", Icon = "map-pin"})
Tabs.Shop = Window:Tab({Name = "Shopping", Icon = "shopping-bag"})
Tabs.Misc = Window:Tab({Name = "Miscellaneous", Icon = "ellipsis"})

-- Blossom native sections are tracked only to keep controls grouped in their intended section.
local CurrentSection = {}
local SectionSide = {}

-- Redz UI runs every element's Callback once on creation with its Default value (that is how _G.Seriality,
-- _B, _G.ChooseWP, ... get their initial state). Blossom only fires on user input, so replay it here.
local InitialCallback = {
    Toggle = function(options, object) return true, object.Value end,
    Slider = function(options, object) return true, object.Value end,
    Dropdown = function(options, object) return options.Default ~= nil, object.Value end,
    Textbox = function(options, object) return options.Default ~= nil, object.Value end,
}
local function WrapSection(section)
    for kind, getInitial in pairs(InitialCallback) do
        local original = section[kind]
        section[kind] = function(self, options)
            local object = original(self, options)
            if type(options) == "table" and type(options.Callback) == "function" and object then
                local fire, value = getInitial(options, object)
                if fire then task.spawn(options.Callback, value) end
            end
            return object
        end
    end
    return section
end

local function CreateSection(tabName, name)
    local side = SectionSide[tabName] == 1 and 2 or 1
    SectionSide[tabName] = side
    CurrentSection[tabName] = WrapSection(Tabs[tabName]:Section({Name = tostring(name or "Main"), Side = side}))
    return CurrentSection[tabName]
end
-- Blossom labels are a fixed 16px row; grow the row so multi-line text doesn't spill over the next controls.
local function FitLabel(labelObject)
    local item, inst = labelObject.Item, labelObject.Instance
    if not (item and inst and item.Section) then return end
    local text = inst.Text
    local multiline = text:find("\n") ~= nil
    inst.TextWrapped = multiline
    inst.TextTruncate = multiline and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd
    inst.TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
    local height = 16
    if multiline then
        local _, breaks = text:gsub("\n", "")
        inst.Size = UDim2.new(inst.Size.X.Scale, inst.Size.X.Offset, 0, 1000)
        local measured = math.ceil(inst.TextBounds.Y)
        height = math.max(16, (measured > 0 and measured or (breaks + 1) * inst.TextSize) + 2)
    end
    inst.Size = UDim2.new(inst.Size.X.Scale, inst.Size.X.Offset, 0, height)
    if item.Height ~= height then
        item.Height = height
        item.Frame.Size = UDim2.new(1, 0, 0, height)
        item.Section:Layout(true)
    end
end
local function UpdateLabel(labelObject, title, value)
    value = value ~= nil and tostring(value):gsub("%s+$", "") or nil
    if value and value:find("\n") then
        labelObject:Set(title .. "\n" .. value)
    else
        labelObject:Set(title .. (value and ("  " .. value) or ""))
    end
    FitLabel(labelObject)
end

-- ====================================================================
-- INFO AND STATUS
-- ====================================================================
CreateSection("Info", "Status Server")

-- Discord Invite
CurrentSection.Info:Label({Name = "Copy link discord community"})
CurrentSection.Info:Button({
    Name = "Discord Community",

    Callback = function()
        setclipboard('https://discord.gg/SE3Fg6nfWD')

        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Discord Community",
            Text = "Link discord copied successfully!",
            Duration = 5
        })
    end
})

-- Game Time
local GameTime = CurrentSection.Info:Label({Name = tostring("Game Time") .. (("") ~= "" and ("  " .. tostring("")) or "")})
function UpdateGameTime()
    local GameTimeValue = math.floor(workspace.DistributedGameTime + 0.5)
    local Hour = math.floor(GameTimeValue / (60^2)) % 24
    local Minute = math.floor(GameTimeValue / (60^1)) % 60
    local Second = math.floor(GameTimeValue / (60^0)) % 60
    UpdateLabel(GameTime, 'Game Time', Hour.." Hour (h) "..Minute.." Minute (m) "..Second.." Second (s)")
end

spawn(function()
    while true do
        UpdateGameTime()
        wait(1)
    end
end)

-- Mirage Island
local MirageCheck = CurrentSection.Info:Label({Name = tostring("Mirage Island") .. (("Status: ") ~= "" and ("  " .. tostring("Status: ")) or "")})
local previousMirageStatus = ""
spawn(function()
    pcall(function()
        while true do
            wait(1)            
            local mirageIslandExists = game.Workspace._WorldOrigin.Locations:FindFirstChild('Mirage Island') ~= nil
            local currentStatus = mirageIslandExists and '✅' or '❌'
            if currentStatus ~= previousMirageStatus then
                UpdateLabel(MirageCheck, 'Mirage Island', 'Status: ' .. currentStatus)
                previousMirageStatus = currentStatus
            end
        end
    end)
end)

-- Kitsune Island
local KitsuneCheck = CurrentSection.Info:Label({Name = tostring("Kitsune Island") .. (("Status: ") ~= "" and ("  " .. tostring("Status: ")) or "")})
local previousKitsuneStatus = ""
spawn(function()
    while task.wait(1) do
        pcall(function()
        local currentStatus = game:GetService("Workspace").Map:FindFirstChild("KitsuneIsland") and '✅' or '❌'
        if currentStatus ~= previousKitsuneStatus then
            UpdateLabel(KitsuneCheck, 'Kitsune Island', 'Status: ' .. currentStatus)
            previousKitsuneStatus = currentStatus
        end
        end)
    end
end)

-- Prehistoric Island
local PrehistoricCheck = CurrentSection.Info:Label({Name = tostring("Prehistoric Island") .. (("Status: ") ~= "" and ("  " .. tostring("Status: ")) or "")})
local previousPrehistoricStatus = ""
task.spawn(function()
    while task.wait(1) do
        pcall(function()
        local currentStatus = game.Workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") and '✅' or '❌'
        if currentStatus ~= previousPrehistoricStatus then
            UpdateLabel(PrehistoricCheck, 'Prehistoric Island', "Status: " .. currentStatus)
            previousPrehistoricStatus = currentStatus
        end
        end)
    end
end)

-- Frozen Dimension
local FrozenCheck = CurrentSection.Info:Label({Name = tostring("Frozen Dimension") .. (("Status: ") ~= "" and ("  " .. tostring("Status: ")) or "")})
local previousFrozenStatus = ""
spawn(function()
    while wait(1) do
        pcall(function()
        local currentStatus = game.Workspace._WorldOrigin.Locations:FindFirstChild('Frozen Dimension') and '✅' or '❌'
        if currentStatus ~= previousFrozenStatus then
            UpdateLabel(FrozenCheck, 'Frozen Dimension', 'Status: ' .. currentStatus)
            previousFrozenStatus = currentStatus
        end
        end)
    end
end)

-- Rip Indra
local RipIndraCheck = CurrentSection.Info:Label({Name = tostring("Rip Indra") .. (("Status: ") ~= "" and ("  " .. tostring("Status: ")) or "")})
local previousRipStatus = ""
spawn(function()
    while wait(1) do
        pcall(function()
        local currentStatus = (game:GetService("ReplicatedStorage"):FindFirstChild("rip_indra True Form") or 
                               game:GetService("Workspace").Enemies:FindFirstChild("rip_indra")) and '✅' or '❌'
        if currentStatus ~= previousRipStatus then
            UpdateLabel(RipIndraCheck, 'Rip Indra', "Status: " .. currentStatus)
            previousRipStatus = currentStatus
        end
        end)
    end
end)

-- Dough King
local DoughKingCheck = CurrentSection.Info:Label({Name = tostring("Dough King") .. (("Status: ") ~= "" and ("  " .. tostring("Status: ")) or "")})
local previousDoughStatus = ""
spawn(function()
    while wait(1) do
        pcall(function()
        local currentStatus = (game:GetService("ReplicatedStorage"):FindFirstChild("Dough King") or 
                               game:GetService("Workspace").Enemies:FindFirstChild("Dough King")) and '✅' or '❌'
        if currentStatus ~= previousDoughStatus then
            UpdateLabel(DoughKingCheck, 'Dough King', "Status: " .. currentStatus)
            previousDoughStatus = currentStatus
        end
        end)
    end
end)

-- Full Moon
local FullMoonCheck = CurrentSection.Info:Label({Name = tostring("Full Moon") .. (("") ~= "" and ("  " .. tostring("")) or "")})
task.spawn(function()
    while task.wait(1) do
        pcall(function()
        local moonTextureId = game:GetService("Lighting").Sky.MoonTextureId
        local moonStatus = "Moon: 0/5"
        
        if moonTextureId == "http://www.roblox.com/asset/?id=9709149431" then
            moonStatus = "Moon: 5/5 (Full Moon) ✅"
        elseif moonTextureId == "http://www.roblox.com/asset/?id=9709149052" then
            moonStatus = "Moon: 4/5"
        elseif moonTextureId == "http://www.roblox.com/asset/?id=9709143733" then
            moonStatus = "Moon: 3/5"
        elseif moonTextureId == "http://www.roblox.com/asset/?id=9709150401" then
            moonStatus = "Moon: 2/5"
        elseif moonTextureId == "http://www.roblox.com/asset/?id=9709149680" then
            moonStatus = "Moon: 1/5"
        end
        
        UpdateLabel(FullMoonCheck, 'Full Moon', moonStatus)
        end)
    end
end)

-- Legendary Sword
local LegendarySwordCheck = CurrentSection.Info:Label({Name = tostring("Legendary Sword") .. (("Status: ") ~= "" and ("  " .. tostring("Status: ")) or "")})
spawn(function()
    -- Status only READS what you own. It used to call LegendarySwordDealer "1"/"2"/"3" every second, which are the
    -- purchase calls ("1" asks which sword is on offer, "2" buys it; the "Buy Legendary Sword" button uses them): standing near the dealer with enough
    -- beli, this label could silently buy swords.
    while wait(5) do
        pcall(function()
            local owned = {}
            for _, name in ipairs({"Shizu", "Saishi", "Oroshi"}) do -- renamed in game from Shisui/Wando/Saddi
                if GetWP(name) then table.insert(owned, name .. " ✅") end
            end
            UpdateLabel(LegendarySwordCheck, 'Legendary Sword', #owned > 0 and table.concat(owned, ", ") or "Not Found")
        end)
    end
end)

-- Cake Prince
local CakePrinceStatus = CurrentSection.Info:Label({Name = tostring("Cake Prince") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    while wait(1) do
        -- the server answers with the boss MODEL (not a string) once he has spawned; string.len on it threw and
        -- killed this loop permanently
        local okCP, cakePrince = pcall(function() return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CakePrinceSpawner") end)
        local killStatus = "Cake Prince: ✅"
        if okCP and type(cakePrince) == "string" and string.len(cakePrince) >= 86 then
            local killCount = string.sub(cakePrince, 39, 41)
            killStatus = "Killed: " .. killCount
        end
        UpdateLabel(CakePrinceStatus, 'Cake Prince', killStatus)
    end
end)

-- Bone
local BoneCount = CurrentSection.Info:Label({Name = tostring("Bone") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    while wait(1) do
        pcall(function()
        local bones = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check")
        UpdateLabel(BoneCount, 'Bone', "You Have: " .. tostring(bones) .. " Bones")
        end)
    end
end)



-- ====================================================================
-- FARMING
-- ====================================================================
-- Select Weapon
local RFSubmarineWorkerSpeak = replicated.Modules.Net["RF/SubmarineWorkerSpeak"]
WeaponDropdown = (CreateSection("Main", "Main"):Dropdown({
    Name = "Select Weapon",

    Options = {"Melee","Sword","Blox Fruit","Gun"},

    Default = "Melee",

    Callback = function(Value)
    _G.ChooseWP = Value
end}))

-- UI Scale
CurrentSection.Main:Dropdown({
    Name = "UI Scale",

    Options = {"Small", "Normal", "Big"},

    Default = "Normal",

    Callback = function(Value)
        local scales = {Small = 0.8, Normal = 1.0, Big = 1.2}
        BlossomUserScale.Scale = scales[Value] or 1.0
    end
})

-- =================
-- Farming (Level, Nearest, Factory Raid, Pirate Raid, Ectoplasm)
-- =================
CreateSection("Main", "Farming")
FarmLevel = CurrentSection.Main:Toggle({
    Name = "Auto Farm Level",

    Default = false,

    Callback = function(Value)
        _G.Level = Value
        if not Value then
            alreadyTeleported = false
            teleporting = false
        end
    end
})
local alreadyTeleported = false
local teleporting = false

ClosetMons = CurrentSection.Main:Toggle({
Name = "Auto Farm Nearest",

Default = false,

Callback = function(Value)
  _G.AutoFarmNear = Value
end})

FactoryRaids = CurrentSection.Main:Toggle({
Name = "Auto Factory Raid",

Default = false,

Callback = function(Value)
  _G.AutoFactory = Value
end})

CastleRaids = CurrentSection.Main:Toggle({
Name = "Auto Pirate Raid",

Default = false,

Callback = function(Value)
  _G.AutoRaidCastle = Value
end})

Ecto = CurrentSection.Main:Toggle({
Name = "Auto Farm Ectoplasm",

Default = false,

Callback = function(Value)
  _G.AutoEctoplasm = Value
end})

-- =================
-- Chest
-- =================
CreateSection("Main", "Chest")
ChestTW = CurrentSection.Main:Toggle({
Name = "Auto Farm Chest",

Default = false,

Callback = function(Value)
  _G.AutoFarmChest = Value
end})

ChestBP = CurrentSection.Main:Toggle({
    Name = "Auto Chest Bypass",

    Default = false,

    Callback = function(Value)
        _G.AutoChestBP = Value

        if Value then
            local LocalPlayer = game:GetService("Players").LocalPlayer
            local IsFarming = false
            local UncheckedChests = {}
            local FirstRun = true

            local function getCharacter()
                if not LocalPlayer.Character then
                    LocalPlayer.CharacterAdded:Wait()
                end
                LocalPlayer.Character:WaitForChild("HumanoidRootPart")
                return LocalPlayer.Character
            end

            local function getChestsSorted()
                if FirstRun then
                    FirstRun = false
                    for _, Object in pairs(game:GetDescendants()) do
                        if Object.Name:find("Chest") and Object.ClassName == "Part" then
                            table.insert(UncheckedChests, Object)
                        end
                    end
                end

                local Chests = {}
                for _, Chest in pairs(UncheckedChests) do
                    if Chest:FindFirstChild("TouchInterest") then
                        table.insert(Chests, Chest)
                    end
                end

                local RootPart = getCharacter().LowerTorso
                table.sort(Chests, function(a, b)
                    return (RootPart.Position - a.Position).Magnitude < (RootPart.Position - b.Position).Magnitude
                end)
                return Chests
            end

            local function runChestLoop()
                if IsFarming then return end
                IsFarming = true

                task.spawn(function()
                    while _G.AutoChestBP and LocalPlayer.Character and LocalPlayer.Character.Parent do
                        local Chests = getChestsSorted()
                        if #Chests > 0 then
                            local RootPart = getCharacter().HumanoidRootPart
                            RootPart.CFrame = Chests[1].CFrame
                        end
                        task.wait(0.1)
                    end
                    IsFarming = false
                end)
            end

            LocalPlayer.CharacterAdded:Connect(function()
                getCharacter()
                task.wait(0.5)
                if _G.AutoChestBP then
                    runChestLoop()
                end
            end)

            runChestLoop()
        end
    end
})

StopI = CurrentSection.Main:Toggle({
Name = "Stop Farm for FOD & Chalice",

Default = true,

Callback = function(Value)
    _G.StopWhenChalice = Value
end})

-- =================
-- Berry
-- =================
CreateSection("Main", "Berry")
Berry = CurrentSection.Main:Toggle({
Name = "Auto Farm Berry",

Default = false,

Callback = function(Value)
  _G.AutoBerry = Value
end})

BerryH = CurrentSection.Main:Toggle({
Name = "Auto Farm Berry + Hop",

Default = false,

Callback = function(Value)
  _G.AutoBerryH = Value
end})

-- =================
-- Farm Mob
-- =================
CreateSection("Main", "Farm Mob")
if World1 then
    CurrentSection.Main:Dropdown({
        Name = "Select Mob",

        Default = Bandit,

        Options = {
            "Bandit", "Monkey", "Gorilla", "Pirate", "Brute",
            "Desert Bandit", "Desert Officer", "Snow Bandit", "Snowman",
            "Chief Petty Officer", "Sky Bandit", "Dark Master", "Toga Warrior",
            "Gladiator", "Military Soldier", "Military Spy",
            "Fishman Warrior", "Fishman Commando",
            "God's Guard", "Shanda", "Royal Squad", "Royal Soldier",
            "Galley Pirate", "Galley Captain",
        },

        Callback = function(Value)
            getgenv().SelectMob = Value
        end
    })
end
if World2 then
    CurrentSection.Main:Dropdown({
        Name = "Select Mob",

        Default = Raider,

        Options = {
            "Raider", "Mercenary", "Swan Pirate", "Factory Staff",
            "Marine Lieutenant", "Marine Captain", "Zombie", "Vampire",
            "Snow Trooper", "Winter Warrior", "Lab Subordinate",
            "Horned Warrior", "Magma Ninja", "Lava Pirate",
            "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer",
            "Arctic Warrior", "Snow Lurker", "Sea Soldier", "Water Fighter",
        },

        Callback = function(Value)
            getgenv().SelectMob = Value
        end
    })
end
if World3 then
    CurrentSection.Main:Dropdown({
        Name = "Select Mob",

        Options = {
            "Pirate Millionaire", "Dragon Crew Warrior", "Dragon Crew Archer",
            "Female Islander", "Giant Islander", "Marine Commodore",
            "Marine Rear Admiral", "Fishman Raider", "Fishman Captain",
            "Forest Pirate", "Mythological Pirate", "Jungle Pirate",
            "Musketeer Pirate", "Reborn Skeleton", "Living Zombie",
            "Demonic Soul", "Posessed Mummy", "Peanut Scout",
            "Peanut President", "Ice Cream Chef", "Ice Cream Commander",
            "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker",
            "Cocoa Warrior", "Chocolate Bar Battler", "Sweet Thief",
            "Candy Rebel", "Candy Pirate", "Snow Demon", "Isle Outlaw",
            "Island Boy", "Sun-kissed Warrior", "Isle Champion",
        },

        Callback = function(Value)
            getgenv().SelectMob = Value
        end
    })
end

CurrentSection.Main:Toggle({
    Name = "Auto Farm Mob",

    Default = false,

    Callback = function(Value)
        _G.AutoKillMob = Value
    end
})

-- =================
-- All Island
-- =================
CreateSection("Main", "Farm Island")
CurrentSection.Main:Dropdown({
    Name = "Select Island",

    Options = (function()
        local list = {}
        for k in pairs(Core.Island or {}) do table.insert(list, k) end
        table.sort(list)
        return list
    end)(),

    Callback = function(Value)
        _G.SelectIsland = Value
    end
})
local IslandData = Core.Island

CurrentSection.Main:Toggle({
    Name = "Auto Farm Island",

    Default = false,

    Callback = function(Value)
        _G.AutoFarmIsland = Value
    end
})

-- =================
-- Elit Hunter
-- =================
CreateSection("Main", "Elite Hunter")

local EliteHunter = CurrentSection.Main:Label({Name = tostring("Elite Hunter") .. (("Status: ❌ | Killed: 0") ~= "" and ("  " .. tostring("Status: ❌ | Killed: 0")) or "")})

spawn(function()
    while wait(1) do
        local currentStatus = (
            game:GetService("ReplicatedStorage"):FindFirstChild("Diablo") or
            game:GetService("ReplicatedStorage"):FindFirstChild("Deandre") or
            game:GetService("ReplicatedStorage"):FindFirstChild("Urban") or
            game:GetService("Workspace").Enemies:FindFirstChild("Diablo") or
            game:GetService("Workspace").Enemies:FindFirstChild("Deandre") or
            game:GetService("Workspace").Enemies:FindFirstChild("Urban")
        ) and "✅" or "❌"

        local ok, progress = pcall(function()
            return replicated.Remotes.CommF_:InvokeServer("EliteHunter", "Progress")
        end)

        local progressStr = tostring((ok and progress) or 0)

        UpdateLabel(EliteHunter, 'Elite Hunter', "Status: " .. currentStatus .. " | Killed: " .. progressStr)
    end
end)

EliteQ = CurrentSection.Main:Toggle({
    Name = "Auto Farm Elite Hunter",

    Default = false,

    Callback = function(Value)
    _G.FarmEliteHunt = Value
end})

EliteH = CurrentSection.Main:Toggle({
	Name = "Auto Farm Elite Hunter + Hop",

	Default = false,

	Callback = function(Value)
	_G.FarmEliteH = Value
end})

-- =================
-- Rip Indra (Rip Indra, Unlock Haki)
-- =================
CreateSection("Main", "Rip Indra")
CurrentSection.Main:Toggle({
Name = "Auto Farm Rip Indra",

Default = false,

Callback = function(Value)
  _G.AutoRipIngay = Value
end})

CurrentSection.Main:Toggle({
Name = "Auto Unlocked Haki",

Default = false,

Callback = function(Value)
  _G.AutoUnHaki = Value
end})

-- =================
-- Cake Prince (Cake Prince, Dough King)
-- =================
CreateSection("Main", "Cake Prince")
local MobKilled = CurrentSection.Main:Label({Name = tostring("Cake Princes") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    while wait(0.2) do
        pcall(function()
            local Killed = string.match(replicated.Remotes.CommF_:InvokeServer("CakePrinceSpawner"), "%d+")
            if Killed then
                UpdateLabel(MobKilled, 'Cake Princes', "Killed : " .. (500 - tonumber(Killed) or 0))
            end
        end)
    end
end)

Cake = CurrentSection.Main:Toggle({
    Name = "Auto Farm Cake Prince",

    Default = false,

    Callback = function(Value)
    _G.Auto_Cake_Prince = Value
end
})

CakeQ = CurrentSection.Main:Toggle({
Name = "Accept Quests",

Default = false,

Callback = function(Value)
  _G.AcceptQuestC = Value
end
})

CakeSM = CurrentSection.Main:Toggle({
    Name = "Auto Summon Cake Prince",

    Default = false,

    Callback = function(Value)
    _G.AutoSpawnCP = Value
end})

CurrentSection.Main:Toggle({
    Name = "Auto Farm Dough King",

    Default = false,

    Callback = function(Value)
        _G.AutoAttackDoughKing = Value
    end
})

CurrentSection.Main:Toggle({
    Name = "Auto Farm Dough King Fully",

    Default = false,

    Callback = function(Value)
        _G.AutoDoughKing = Value
    end
})

CurrentSection.Main:Toggle({
    Name = "Auto Farm Dough King + Hop",

    Default = false,

    Callback = function(Value)
        _G.AutoHop_Dough = Value
    end
})

-- =================
-- Bone
-- =================
CreateSection("Main", "Bone")
local CheckingBone = CurrentSection.Main:Label({Name = tostring("Bones") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    while wait(1) do
        pcall(function()
            local bonesCount = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check")
            UpdateLabel(CheckingBone, 'Bones', "Bones : " .. tostring(bonesCount))
        end)
    end
end)

CurrentSection.Main:Toggle({
    Name = "Auto Farm Bone",

    Default = false,

    Callback = function(Value)
        _G.AutoFarm_Bone = Value
    end
})

BoneQ = CurrentSection.Main:Toggle({
Name = "Accept Quests",

Default = false,

Callback = function(Value)
  _G.AcceptQuestB = Value
end
})

RanBone = CurrentSection.Main:Toggle({
Name = "Auto Random Bones",

Default = false,

Callback = function(Value)
  _G.Auto_Random_Bone = Value
end})

CurrentSection.Main:Toggle({
Name = "Auto Soul Reaper",

Default = false,

Callback = function(Value)
  _G.AutoHytHallow = Value
end})

Lucky = CurrentSection.Main:Toggle({
Name = "Auto Try Luck Gravestone",

Default = false,

Callback = function(Value)
  _G.TryLucky = Value
end})

Pray = CurrentSection.Main:Toggle({
Name = "Auto Pray Gravestone",

Default = false,

Callback = function(Value)
  _G.Praying = Value
end})

-- =================
-- Tyrant of the Skies
-- =================
CreateSection("Main", "Tyrant of the Skies")
local TyrantStatus = CurrentSection.Main:Label({Name = tostring("Boss Spawn") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    pcall(function()
        while wait(1) do
            if workspace.Enemies:FindFirstChild("Tyrant of the Skies") then
                UpdateLabel(TyrantStatus, 'Boss Spawn', "✅")
            else
                UpdateLabel(TyrantStatus, 'Boss Spawn', "❌")
            end
        end
    end)
end)

local EyeStatus = CurrentSection.Main:Label({Name = tostring("Check Status Eyes") .. (("") ~= "" and ("  " .. tostring("")) or "")})
task.spawn(function()
    local alerted = false
    while task.wait(1) do
        -- Tiki Outpost is streamed out when you are far away; the unprotected call threw and killed this thread for good
        local okEye, current, full = pcall(Check_Eye)
        if okEye then
            UpdateLabel(EyeStatus, 'Check Status Eyes', "Eyes: " .. current .. "/4")

            if full and not alerted then
                alerted = true
            elseif not full then
                alerted = false
            end
        end
    end
end)

FarmTyrant = CurrentSection.Main:Toggle({
Name = "Auto Farm Tyrant of the Skies",

Default = false,

Callback = function(Value) 
    _G.FarmTyrant = Value 
end})

FarmPhaBinh = CurrentSection.Main:Toggle({
Name = "Auto Summon Tyrant of the Skies",

Default = false,

Callback = function(Value)
    _G.FarmPhaBinh = Value
end})

-- =================
-- Materia
-- =================
CreateSection("Main", "Material")
Test = CurrentSection.Main:Dropdown({
Name = "Select Material",

Options = MaterialList,

Callback = function(Value)
	getgenv().SelectMaterial = Value
end
})

Toggle = CurrentSection.Main:Toggle({
Name = "Auto Farm Material",

Default = false,

Callback = function(Value)
    getgenv().AutoMaterial = Value
end
})

-- =================
-- Boss
-- =================
CreateSection("Main", "Boss")
BossDropdown = CurrentSection.Main:Dropdown({
Name = "Select Boss",

Options = BossList,

Callback = function(value)
	_G.FindBoss = value
end
})

FarmBoss = CurrentSection.Main:Toggle({
    Name = "Auto Farm Boss",

    Default = false,

    Callback = function(value)
        _G.FarmBoss = value
    end
})

BossQ = CurrentSection.Main:Toggle({
    Name = "Accept Quests",

    Default = true,

    Callback = function(Value)
        _G.AcceptQuestBoss = Value
    end
})

FarmAllBoss = CurrentSection.Main:Toggle({
   Name = "Auto Farm All Boss",

    Default = false,

Callback = function(Value)
    _G.AutoFarmAllBoss = Value
end})

-- =================
-- Mastery
-- =================
CreateSection("Main", "Mastery")
local posMastery = {"Cake","Bone"}
local Mastery_Config = CurrentSection.Main:Dropdown({
Name = "Choose Island",

		Options = posMastery,

		Default = Bone,

		Callback = function(Value)
  SelectIsland = Value
end})

CurrentSection.Main:Label({Name = "Switches to mastery weapon moves when NPC HP drops below this percent"})
CurrentSection.Main:Slider({Name = "NPC Health % Switch to Weapon",

	Min = 10,

	Max = 95,

	Default = 70,

	Callback = function(Y)
		_G.MasteryHealthPct = Y;
	end});

CurrentSection.Main:Label({Name = "Select which skills to spam (locked skills are auto-skipped)"})
CurrentSection.Main:Dropdown({
    Name = "Select Skills",

    Options = {"Z", "X", "C", "V", "F", "Y"},

    Default = {"Z", "X", "C", "V", "F"},
Multi = true,

    Callback = function(Value)
        local selected = {}
        for _, option in ipairs({"Z", "X", "C", "V", "F", "Y"}) do
            if Value[option] then
                table.insert(selected, option)
            end
        end
        _G.SelectedMasterySkills = selected
    end
})

local MasteryFruits = CurrentSection.Main:Toggle({
Name = "Auto Mastery Fruits",

Default = false,

Callback = function(Value)
  _G.FarmMastery_Dev = Value
end})

local MasteryGun = CurrentSection.Main:Toggle({
Name = "Auto Mastery Gun",

Default = false,

Callback = function(Value)
  _G.FarmMastery_G = Value
end})

local MasterySword = CurrentSection.Main:Toggle({
Name = "Auto Mastery All Sword",

Default = false,

Callback = function(Value)
  _G.FarmMastery_S = Value
end})



-- ====================================================================
-- SETTING
-- ====================================================================
CreateSection("Settings", "Setting")
Initialize = CurrentSection.Settings:Toggle({
Name = "Fast Attack",

Default = true,

Callback = function(Value)
  _G.Seriality = Value
end})

Bringmob = CurrentSection.Settings:Toggle({
Name = "Bring Mobs",

Default = true,

Callback = function(Value)
  _B = Value
end})

CurrentSection.Settings:Toggle({
    Name = "Auto Hop Server with time",

    Default = false,

    Callback = function(Value)
        _G.AutoHopServer = Value
        if not Value then
            _G.HopTimer = nil
        end
    end
})

CurrentSection.Settings:Slider({
    Name = "Hop Delay (Minutes)",

    Min = 5,

    Max = 120,

    Default = 30,
Decimals = 0,

    Callback = function(Value)
        _G.HopDelay = Value * 60
    end
})

CurrentSection.Settings:Toggle({
    Name = "Auto Set Spawn Point",

    Default = false,

    Callback = function(Value)
        getgenv().Set = Value
        if Value then
            pcall(function()
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SetSpawnPoint")
            end)
        end
    end
})

BusuAura = CurrentSection.Settings:Toggle({
Name = "Auto Turn on Buso",

Default = true,

Callback = function(Value)
  Boud = Value
end})
CurrentSection.Settings:Toggle({
    Name = "Auto Haki Observation",

    Default = false,

    Callback = function(Value)
        getgenv().Observation = Value
    end
})

RaceV3Aura = CurrentSection.Settings:Toggle({
Name = "Auto Turn on Race V3",

Default = false,

Flag = "AutoTurnonRaceV3",

Callback = function(Value)
  _G.RaceClickAutov3 = Value
end})

RaceV4Aura = CurrentSection.Settings:Toggle({
Name = "Auto Turn on Race V4",

Default = false,

Callback = function(Value)
  _G.RaceClickAutov4 = Value
end})

RandomAround = CurrentSection.Settings:Toggle({
Name = "Auto Turn on Spin  xyz",

Default = false,

Callback = function(Value)
  RandomCFrame = Value
end})

SafeModes = CurrentSection.Settings:Toggle({
Name = "Safe Mode",

Default = false,

Callback = function(Value)
  _G.Safemode = Value
end})

CurrentSection.Settings:Label({Name = "Removes slash and sword visual effects for better visibility"})
DisableHitVFX = CurrentSection.Settings:Toggle({
    Name = "Remove Hit VFX",

    Default = false,

    Callback = function(Value)
        _G.DestroyHit = Value
    end
})

local HitEffects = {"SlashHit", "CurvedRing", "SwordSlash", "SlashTail"}
RmvVFX = CurrentSection.Settings:Toggle({
Name = "Remove Death & Respawned VFX",

Default = false,

Callback = function(Value)
  RDeath = Value
end})

DisblesNotify = CurrentSection.Settings:Toggle({
Name = "Disable Notify",

Default = false,

Callback = function(Value)
  RemoveDamage = Value
end})

CurrentSection.Settings:Toggle({
    Name = "Anti AFK",

    Default = true,

    Callback = function(Value)
        if Value then
            local vu = game:GetService("VirtualUser")
            repeat wait() until game:IsLoaded()
            game:GetService("Players").LocalPlayer.Idled:Connect(function()
                vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                wait(1)
                vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            end)
        end
    end
})

CurrentSection.Settings:Toggle({
    Name = "Auto Anti - Admin Join Server",

    Default = true,

    Callback = function(Value)
        getgenv().HopServerAdmin = Value
    end
})

CurrentSection.Settings:Toggle({
    Name = "No Clip",

    Default = false,

    Callback = function(Value)
        getgenv().NoClip = Value
    end
})



-- ====================================================================
-- FISHING
-- ====================================================================
CreateSection("Fish", "Fishing")
CurrentSection.Fish:Dropdown({
    Name = "Select Fishing Rod",

    Options = {"Fishing Rod", "Gold Rod", "Shark Rod", "Shell Rod", "Treasure Rod"},

    Default = "Fishing Rod",

    Callback = function(Value)
        _G.SelectedRod = Value
    end
})

BaitDropdown = CurrentSection.Fish:Dropdown({
    Name = "Select Bait",

    Options = {"Basic Bait", "Kelp Bait", "Good Bait", "Abyssal Bait", "Frozen Bait", "Epic Bait", "Carnivore Bait"},

    Default = "Basic Bait",

    Callback = function(Value)
        _G.SelectedBait = Value
        if _G.AutoBuyBait then
            pcall(function()
                Remotes.RFCraft:InvokeServer("Craft", _G.SelectedBait, {})
            end)
        end
    end
})

BuyBaitToggle = CurrentSection.Fish:Toggle({
    Name = "Auto Buy Bait",

    Default = false,

    Callback = function(Value)
        _G.AutoBuyBait = Value
        if Value then
            pcall(function()
                Remotes.RFCraft:InvokeServer("Craft", _G.SelectedBait, {})
            end)
        end
    end
})

FishingToggle = CurrentSection.Fish:Toggle({
    Name = "Auto Fishing",

    Default = false,

    Callback = function(Value)
        _G.AutoFishing = Value
    end
})

SellFishToggle = CurrentSection.Fish:Toggle({
    Name = "Auto Sell Fish",

    Default = false,

    Callback = function(Value)
        _G.AutoSellFish = Value

        if Value then
            pcall(function()
                Remotes.RFJobsRemoteFunction:InvokeServer("FishingNPC", "SellFish")
            end)
        end
    end
})

FishingQ = CurrentSection.Fish:Toggle({
Name = "Auto Quest Fishing",

Default = false,

Callback = function(Value)
    _G.AutoFishingQuest = Value
end})

QuestToggle = CurrentSection.Fish:Toggle({
    Name = "Auto Complete Quest",

    Default = false,

    Callback = function(Value)
        _G.AutoQuestComplete = Value

        if Value then
            pcall(function()
                Remotes.RFJobsRemoteFunction:InvokeServer("FishingNPC", "FinishQuest")
            end)
        end
    end
})

SpamSkillZ = CurrentSection.Fish:Toggle({
Name = "Auto Spam Skill Z",

Default = false,

Callback = function(Value)
    _G.AutoSkillZ = Value
end})




-- ====================================================================
-- QUEST AND ITEM
-- ====================================================================
TravelDress = (CreateSection("Quests", "Main"):Toggle({
Name = "Auto Quest Sea 2",

Default = false,

Callback = function(Value)
  _G.TravelDres = Value
end}))

Zou = CurrentSection.Quests:Toggle({
Name = "Auto Quest Sea 3",

Default = false,

Callback = function(Value)
  _G.AutoZou = Value
end})

-- =================
-- Tushita + Yama
-- =================
CreateSection("Quests", "Tushita + Yama")
Q = CurrentSection.Quests:Toggle({
Name = "Auto Tushita Sword",

Default = false,

Callback = function(Value)
  _G.Auto_Tushita = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Yama Sword",

Default = false,

Callback = function(Value)
  _G.Auto_Yama = Value
end})

-- =================
-- Skull Guitar
-- =================
CreateSection("Quests", "Skull Guitar")
local CheckSoul = CurrentSection.Quests:Label({Name = tostring("Skull Guitar Quests") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    while wait(0.2) do
        pcall(function()
            if Quest1 == true then 
                UpdateLabel(CheckSoul, 'Skull Guitar Quests', "Quest Number : Quest1")
            elseif Quest2 == true then 
                UpdateLabel(CheckSoul, 'Skull Guitar Quests', "Quest Number : Quest2")
            elseif Quest3 == true then 
                UpdateLabel(CheckSoul, 'Skull Guitar Quests', "Quest Number : Quest3")
            elseif Quest4 == true then 
                UpdateLabel(CheckSoul, 'Skull Guitar Quests', "Quest Number : Quest4")
            elseif GetWP("Skull Guitar") then 
                UpdateLabel(CheckSoul, 'Skull Guitar Quests', "Quest Number : Collect!!")
            else 
                UpdateLabel(CheckSoul, 'Skull Guitar Quests', "Quest Number : No Quest!!")
            end
        end)
    end
end)

CurrentSection.Quests:Toggle({
Name = "Auto Skull Guitar",

Default = false,

Callback = function(Value)
  _G.Auto_Soul_Guitar = Value
end})

CurrentSection.Quests:Toggle({
Name = "Auto Farm Material Skull Guitar",

Default = false,

Callback = function(Value)
  _G.AutoMatSoul = Value
end})

-- =================
-- CDK
-- =================
CreateSection("Quests", "Cursed Dual Katana")
local CheckCDK = CurrentSection.Quests:Label({Name = tostring("Number Cursed Dual Katana quests") .. (("Quest Numbers :") ~= "" and ("  " .. tostring("Quest Numbers :")) or "")})
spawn(function()  
    while wait(0.2) do 
        if QuestYama_1 == true then 
            UpdateLabel(CheckCDK, 'Number Cursed Dual Katana quests', "Quest Numbers : yama quest 1") 
        elseif QuestYama_2 == true then
            UpdateLabel(CheckCDK, 'Number Cursed Dual Katana quests', "Quest Numbers : yama quest 2") 
        elseif QuestYama_3 == true then
            UpdateLabel(CheckCDK, 'Number Cursed Dual Katana quests', "Quest Numbers : yama quest 3") 
        elseif QuestTushita_1 == true then
            UpdateLabel(CheckCDK, 'Number Cursed Dual Katana quests', "Quest Numbers : tushita quest 1") 
        elseif QuestTushita_2 == true then
            UpdateLabel(CheckCDK, 'Number Cursed Dual Katana quests', "Quest Numbers : tushita quest 2") 
        elseif GetWP("Cursed Dual Katana") then
            UpdateLabel(CheckCDK, 'Number Cursed Dual Katana quests', "Quest Numbers : CDK done!!")
        end 
    end
end)
Q = CurrentSection.Quests:Toggle({
Name = "Auto Get CDK Last Quest",

Default = false,

Callback = function(Value)
  _G.CDK = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Yama CDK",

Default = false,

Callback = function(Value)
  _G.CDK_YM = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Tushita CDK",

Default = false,

Callback = function(Value)
  _G.CDK_TS = Value
end})

-- =================
-- TTK
-- =================
CreateSection("Quests", "True Triple Katana")
CurrentSection.Quests:Button({
Name = "Buy Legendary Sword",

Callback = function()
  replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer","1")
  replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer","2")
  replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer","3")
end})

CurrentSection.Quests:Button({
Name = "Buy True Triple Katana Sword",

Callback = function()
  replicated.Remotes.CommF_:InvokeServer("MysteriousMan","2")
end})

Q = CurrentSection.Quests:Toggle({
Name = "Tween to Legendary Sword Dealer",

Default = false,

Callback = function(Value)
  _G.Tp_LgS = Value
end})


-- =================
-- Rengoku
-- =================
CreateSection("Quests", "Rengoku")
Q = CurrentSection.Quests:Toggle({
Name = "Auto Rengoku Sword",

Default = false,

Callback = function(Value)
  _G.IceBossRen = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Key Rengoku",

Default = false,

Callback = function(Value)
  _G.KeysRen = Value
end})

-- =================
-- All Sword
-- =================
CreateSection("Quests", "Sword")
Q = CurrentSection.Quests:Toggle({
Name = "Auto Pole V1",

Default = false,

Callback = function(Value)
  _G.AutoPole = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Pole V2",

Default = false,

Callback = function(Value)
  _G.AutoPoleV2 = Value
end})

CurrentSection.Quests:Toggle({
Name = "Auto Saw Sword",

Default = false,

Callback = function(Value)
  _G.AutoSaw = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Saber Sword",

Default = false,

Callback = function(Value)
  _G.AutoSaber = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Warden Sword",

Default = false,

Callback = function(Value)
  _G.WardenBoss = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Long Sword",

Default = false,

Callback = function(Value)
  _G.LongsWord = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Canvendish Sword",

Default = false,

Callback = function(Value)
  _G.Auto_Cavender = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Twin Hooks",

Default = false,

Callback = function(Value)
  _G.TwinHook = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Bigmom",

Default = false,

Callback = function(Value)
  _G.AutoBigmom = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Midnight Blade",

Default = false,

Callback = function(Value)
  _G.AutoEcBoss = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Black Spikey",

Default = false,

Callback = function(Value)
  _G.BlackSpikey = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Dragon Trident",

Default = false,

Callback = function(Value)
  _G.AutoTridentW2 = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Bisento V2",

Default = false,

Callback = function(Value)
  _G.Greybeard = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Dark Blade V3",

Default = false,

Callback = function(Value)
  _G.DarkBladev3 = Value
end})

-- =================
-- Accessories
-- =================
CreateSection("Quests", "Accessories")
Q = CurrentSection.Quests:Toggle({
Name = "Auto Usoap's Hat",

Default = false,

Callback = function(Value)
  _G.AutoGetUsoap = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Marine Coat",

Default = false,

Callback = function(Value)
  _G.MarinesCoat = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Swan Coat",

Default = false,

Callback = function(Value)
  _G.SwanCoat = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Swan Glasses",

Default = false,

Callback = function(Value)
  _G.Auto_SwanGG = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Lei Accessory",

Default = false,

Callback = function(Value)
  _G.AutoKilo = Value
end})

-- =================
-- Gun
-- =================
CreateSection("Quests", "Gun")
Q = CurrentSection.Quests:Toggle({
Name = "Auto Serpent Bow",

Default = false,

Callback = function(Value)
  _G.AutoSerpentBow = Value
end})

-- =================
-- Other
-- =================
CreateSection("Quests", "Other")
Q = CurrentSection.Quests:Toggle({
Name = "Auto Cybrog",

Default = false,

Callback = function(Value)
  _G.AutoColShad = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Darkbeard",

Default = false,

Callback = function(Value)
  _G.Auto_Def_DarkCoat = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Unlocked DonSwan",

Default = false,

Callback = function(Value)
  _G.Auto_DonAcces = Value
end})

Bartilo = CurrentSection.Quests:Toggle({
Name = "Auto Done Bartilo Quest",

Default = false,

Callback = function(Value)
  _G.Bartilo_Quest = Value
end})

CitizenQ = CurrentSection.Quests:Toggle({
Name = "Auto Done Citizen Quest",

Default = false,

Callback = function(Value)
  _G.CitizenQuest = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Training Dummy",

Default = false,

Callback = function(Value)
  _G.DummyMan = Value
end})

-- =================
-- Haki Color
-- =================
CreateSection("Quests", "Haki Color")
CurrentSection.Quests:Button({
Name = "Buy Buso Colors",

Callback = function()
  replicated.Remotes.CommF_:InvokeServer("ColorsDealer","2")
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Rainbow Haki",

Default = false,

Callback = function(Value)
  _G.Auto_Rainbow_Haki = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Accept Rainbow Haki Quest",

Default = false,

Callback = function(Value)
  _G.GetQFast = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Teleport Barista Cousin",

Default = false,

Callback = function(Value)
  _G.Tp_MasterA = Value
end})

-- =================
-- Observation
-- =================
CreateSection("Quests", "Observation")
Q = CurrentSection.Quests:Toggle({
Name = "Auto Farm Observation",

Default = false,

Callback = function(Value)
  _G.obsFarm = Value
end})

Q = CurrentSection.Quests:Toggle({
Name = "Auto Observation V2",

Default = false,

Callback = function(Value)
  _G.AutoKenVTWO = Value
end})

-- =================
-- Fighting Style
-- =================
CreateSection("Quests", "Fighting Style")
SuperHuman = CurrentSection.Quests:Toggle({
Name = "Auto Superhuman",

Default = false,

Callback = function(Value)
  _G.Auto_SuperHuman = Value
end})
DeathStep = CurrentSection.Quests:Toggle({
Name = "Auto DeathStep",

Default = false,

Callback = function(Value)
  _G.AutoDeathStep = Value
end})
SharkManV2 = CurrentSection.Quests:Toggle({
Name = "Auto Sharkman Karate",

Default = false,

Callback = function(Value)
  _G.Auto_SharkMan_Karate = Value
end})
ElectricClaw = CurrentSection.Quests:Toggle({
Name = "Auto ElectricClaw",

Default = false,

Callback = function(Value)
  _G.Auto_Electric_Claw = Value
end})
DragonTalon = CurrentSection.Quests:Toggle({
Name = "Auto DragonTalon",

Default = false,

Callback = function(Value)
  _G.AutoDragonTalon = Value
end})
Godhuman = CurrentSection.Quests:Toggle({
Name = "Auto Godhuman",

Default = false,

Callback = function(Value)
  _G.Auto_God_Human = Value
end})
SanguineArt = CurrentSection.Quests:Toggle({
Name = "Auto SanguineArt",

Default = false,

Callback = function(Value)
  _G.Snaguine = Value
end})



-- ====================================================================
-- SEA EVENT
-- ====================================================================
CreateSection("SeaEvent", "Main"):Button({
    Name = "Remove Lighting Effect",

    Callback = function()
        game:GetService("Lighting").BaseAtmosphere:Destroy()
    end
})

CurrentSection.SeaEvent:Toggle({
    Name = "Ship Speed Modifier",

    Default = false,

    Callback = function(Value)
        getgenv().SpeedBoat = Value
    end
})

game:GetService("RunService").RenderStepped:Connect(function()
    if getgenv().SpeedBoat then
        local plr = game:GetService("Players").LocalPlayer
        if plr.Character and plr.Character:FindFirstChild("Humanoid") then
            if plr.Character.Humanoid.Sit then
                for _, boat in pairs(game:GetService("Workspace").Boats:GetChildren()) do
                    local seat = boat:FindFirstChildWhichIsA("VehicleSeat")
                    if seat then
                        seat.MaxSpeed = SetSpeedBoat
                    end
                end
            end
        end
    end
end)

CurrentSection.SeaEvent:Slider({
    Name = "Ship Speed",

    Min = 0,

    Max = 1000,
Decimals = 0,

    Default = 300,

    Callback = function(Value)
        SetSpeedBoat = Value
    end
})

CurrentSection.SeaEvent:Toggle({
    Name = "Auto Press W",

    Default = false,

    Callback = function(Value)
        getgenv().AutoPressW = Value
    end
})

CurrentSection.SeaEvent:Toggle({
    Name = "No Clip Ship",

    Default = false,

    Callback = function(Value)
        getgenv().NoClipShip = Value
    end
})

-- =================
-- Sea Event
-- =================
CreateSection("SeaEvent", "Sea Event")
Q = CurrentSection.SeaEvent:Dropdown({
    Name = "Select Boats",

	Options = ListSeaBoat,

	Callback = function(Value)
        _G.SelectedBoat = Value
    end
})

CurrentSection.SeaEvent:Button({
Name = "Buy Boats",

Callback = function()
  replicated.Remotes.CommF_:InvokeServer("BuyBoat",_G.SelectedBoat)
end})

Q = CurrentSection.SeaEvent:Dropdown({
Name = "Select Sea Level",

Options = ListSeaZone,

Callback = function(Value)
  _G.DangerSc = Value
end})

Q = CurrentSection.SeaEvent:Toggle({
Name = "Auto Sail Boat",

Default = false,

Callback = function(Value)
  _G.SailBoats = Value
end})

-- =================
-- Sea Event Entity
-- =================
CreateSection("SeaEvent", "Sea Event Entity")
CurrentSection.SeaEvent:Toggle({
Name = "Auto Shark",

Default = false,

Callback = function(Value)
  _G.Shark = Value
end})
CurrentSection.SeaEvent:Toggle({
Name = "Auto Piranha",

Default = false,

Callback = function(Value)
  _G.Piranha = Value
end})
CurrentSection.SeaEvent:Toggle({
Name = "Auto Terror Shark",

Default = false,

Callback = function(Value)
  _G.TerrorShark = Value
end})
CurrentSection.SeaEvent:Toggle({
Name = "Auto Fish Crew Member",

Default = false,

Callback = function(Value)
  _G.MobCrew = Value
end})
CurrentSection.SeaEvent:Toggle({
Name = "Auto Haunted Crew Member",

Default = false,

Callback = function(Value)
  _G.HCM = Value
end})
CurrentSection.SeaEvent:Toggle({
Name = "Auto Attack PirateGrandBrigade",

Default = false,

Callback = function(Value)
  _G.PGB = Value
end})
CurrentSection.SeaEvent:Toggle({
Name = "Auto Attack Fish Boat",

Default = false,

Callback = function(Value)
  _G.FishBoat = Value
end})
CurrentSection.SeaEvent:Toggle({
Name = "Auto Attack Sea Beast",

Default = false,

Callback = function(Value)
  _G.SeaBeast1 = Value
end})

-- =================
-- Crafting Item
-- =================
CreateSection("SeaEvent", "Sea Event Crafting")
CurrentSection.SeaEvent:Button({
Name = "Craft SharkTooth",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "SharkTooth"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.SeaEvent:Button({
Name = "Craft TerrorJaw",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "TerrorJaw"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.SeaEvent:Button({
Name = "Craft SharkAnchor",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "SharkAnchor"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.SeaEvent:Button({
Name = "Craft LeviathanCrown",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "LeviathanCrown"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.SeaEvent:Button({
Name = "Craft LeviathanShield",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "LeviathanShield"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.SeaEvent:Button({
Name = "Craft LeviathanBoat",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "LeviathanBoat"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.SeaEvent:Button({
Name = "Craft LegendaryScroll",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "LegendaryScroll"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.SeaEvent:Button({
Name = "Craft MythicalScroll",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "MythicalScroll"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})

-- =================
-- Race V2 And V3
-- =================
CreateSection("SeaEvent", "Kitsune Event")
local Check_Kitsu = CurrentSection.SeaEvent:Label({Name = tostring("Kitsune Island Status") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    while wait(0.2) do
        if workspace.Map:FindFirstChild("KitsuneIsland") or workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island") then
            UpdateLabel(Check_Kitsu, 'Kitsune Island Status', "Kitsune Island : True")
        else
            UpdateLabel(Check_Kitsu, 'Kitsune Island Status', "Kitsune Island : False")
        end
    end
end)

CurrentSection.SeaEvent:Toggle({
Name = "Auto Find Kitsune Island",

Default = false,

Callback = function(Value)
  _G.AutofindKitIs = Value
end})

CurrentSection.SeaEvent:Toggle({
Name = "Auto Teleport to Shrine Actived",

Default = false,

Callback = function(Value)
  _G.tweenShrine = Value
end})

CurrentSection.SeaEvent:Toggle({
Name = "Auto Collect Azure Ember",

Default = false,

Callback = function(Value)
  _G.Collect_Ember = Value
end})

CurrentSection.SeaEvent:Toggle({
Name = "Auto Trade Azure Ember",

Default = false,

Callback = function(Value)
  _G.Trade_Ember = Value
end})

CurrentSection.SeaEvent:Button({
Name = "Trade Azure Ember",

Callback = function()
  replicated.Modules.Net:FindFirstChild("RF/KitsuneStatuePray"):InvokeServer()
end})

CurrentSection.SeaEvent:Button({
Name = "Talk with kitsune statue",

Callback = function()
  replicated.Modules.Net:FindFirstChild("RE/TouchKitsuneStatue"):FireServer()
end})

-- =================
-- Frozen Dimension
-- =================
CreateSection("SeaEvent", "Frozen Dimension")
local FloD = CurrentSection.SeaEvent:Label({Name = tostring("FrozenDimension Status") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    pcall(function()
        while wait(0.2) do
            if workspace._WorldOrigin.Locations:FindFirstChild('Frozen Dimension') then
                UpdateLabel(FloD, 'FrozenDimension Status', 'Frozen Dimension : True')
            else
                UpdateLabel(FloD, 'FrozenDimension Status', 'Frozen Dimension : False')
            end
        end
    end)
end)
local SPYING = CurrentSection.SeaEvent:Label({Name = tostring("Spy Status") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    while wait(0.2) do
        pcall(function()
            local spycheck = string.match(replicated.Remotes.CommF_:InvokeServer("InfoLeviathan", "1"), "%d+")
            if spycheck then 
                UpdateLabel(SPYING, 'Spy Status', "Spy Leviathan : " .. tostring(spycheck))
                if tonumber(spycheck) == 5 then
                    UpdateLabel(SPYING, 'Spy Status', "Spy Leviathan : Already Done!!")
                end
            end
        end)
    end
end)

CurrentSection.SeaEvent:Button({
    Name = "Buy Spy",

    Callback = function()
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("InfoLeviathan", "2")
    end
})

CurrentSection.SeaEvent:Toggle({
Name = "Auto Teleport Frozen Dimension",

Default = false,

Callback = function(Value)
  _G.FrozenTP = Value
end})

CurrentSection.SeaEvent:Toggle({
Name = "Auto Drive To Hydra Island",

Default = false,

Callback = function(Value)
  _G.SailBoat_Hydra = Value
end})

CurrentSection.SeaEvent:Toggle({
Name = "Auto Attack Leviathan",

Default = false,

Callback = function(Value)
  _G.Leviathan1 = Value
end})




-- ====================================================================
-- VOLCANO EVENT
-- ====================================================================
CreateSection("Prehistoric", "Dojo")
CurrentSection.Prehistoric:Button({Name = "Teleport To Dragon Dojo",

    Callback = function()
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(5661.5322265625, 1013.0907592773438, - 334.9649963378906))
        _tp(CFrame.new(5814.42724609375, 1208.3267822265625, 884.5785522460938))
    end
})

DojoQ = CurrentSection.Prehistoric:Toggle({
Name = "Auto Dojo Trainer",

Default = false,

Callback = function(Value)
  _G.Dojoo = Value
end})

BlazeEM = CurrentSection.Prehistoric:Toggle({
Name = "Auto Dragon Hunter",

Default = false,

Callback = function(Value)
  _G.FarmBlazeEM = Value
end})

-- =================
-- Race Draco
-- =================
CreateSection("Prehistoric", "Droco Trial")
Toggle = CurrentSection.Prehistoric:Toggle({
Name = "Tween To Upgrade Droco Trial",

Default = false,

Callback = function(Value)
  _G.UPGDrago = Value
end})

Toggle = CurrentSection.Prehistoric:Toggle({
Name = "Auto Draco V1",

Default = false,

Callback = function(Value)
  _G.DragoV1 = Value
end})

fireflower = CurrentSection.Prehistoric:Toggle({
Name = "Auto Draco V2",

Default = false,

Callback = function(Value)
  _G.AutoFireFlowers = Value
end})

Toggle = CurrentSection.Prehistoric:Toggle({
Name = "Auto Draco V3",

Default = false,

Callback = function(Value)
  _G.DragoV3 = Value
end})

Toggle = CurrentSection.Prehistoric:Toggle({
Name = "Auto Relic Draco Trial",

Default = false,

Callback = function(Value)
  _G.Relic123 = Value
end})

Toggle = CurrentSection.Prehistoric:Toggle({
Name = "Auto Train Droco v4",

Default = false,

Callback = function(Value)
  _G.TrainDrago = Value
end})

dragoTpVolcano = CurrentSection.Prehistoric:Toggle({
Name = "Tween to Droco Trials",

Default = false,

Callback = function(Value)
  _G.TpDrago_Prehis = Value
end})

bdrago = CurrentSection.Prehistoric:Toggle({
Name = "Swap Drago Race",

Default = false,

Callback = function(Value)
  _G.BuyDrago = Value
end})

UpTalon = CurrentSection.Prehistoric:Toggle({
Name = "Upgrade Dragon Talon With Uzoth",

Default = false,

Callback = function(Value)
  _G.DT_Uzoth = Value
end})

-- =================
-- Volcano Crafting
-- =================
CreateSection("Prehistoric", "Volcano Crafting")
CurrentSection.Prehistoric:Button({
Name = "Craft Dragonheart",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "Dragonheart"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.Prehistoric:Button({
Name = "Craft Dragonstorm",

Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "Dragonstorm"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.Prehistoric:Button({
    Name = "Craft Dino Hood",

    Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "DinoHood"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})
CurrentSection.Prehistoric:Button({
    Name = "Craft T-Rex Skull",

    Callback = function()
        local args = {
            [1] = "CraftItem",
            [2] = "Craft",
            [3] = "TRexSkull"
        }
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    end
})

-- =================
-- Prehistoric Island
-- =================
CreateSection("Prehistoric", "Prehistoric Island")
local Check_Volcano = CurrentSection.Prehistoric:Label({Name = tostring("Prehistoric Island Status") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    while wait(0.2) do
        if workspace.Map:FindFirstChild("PrehistoricIsland") or workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") then
            UpdateLabel(Check_Volcano, 'Prehistoric Island Status', "Prehistoric Island : True")
        else
            UpdateLabel(Check_Volcano, 'Prehistoric Island Status', "Prehistoric Island : False")
        end
    end
end)

CurrentSection.Prehistoric:Button({
    Name = "Craft Volcanic Magnet",

    Callback = function()
        local RF = game:GetService("ReplicatedStorage").Modules.Net["RF/Craft"]

        RF:InvokeServer(
            "PossibleHardcode",
            "Volcanic Magnet"
        )
    end
})

CurrentSection.Prehistoric:Toggle({
    Name = "Craft Volcanic Magnet",

    Default = false,

    Callback = function(Value)
        getgenv().AutoCraftVolcanic = Value
    end
})

CurrentSection.Prehistoric:Toggle({
    Name = "Auto Find Prehistoric Island",

    Default = false,

    Callback = function(Value)
        _G.Prehis_Find = Value; PrehisUser.Find = Value
    end
})

local targetDestination = nil
CurrentSection.Prehistoric:Toggle({
    Name = "Auto Start Volcano Event",

    Default = false,

    Callback = function(Value)
        _G.AutoStartPrehistoric = Value
    end
})

CurrentSection.Prehistoric:Toggle({
    Name = "Auto Patch Volcano Event",

    Default = false,

    Callback = function(Value)
        _G.Prehis_Skills = Value; PrehisUser.Skills = Value
    end
})

Kaura = CurrentSection.Prehistoric:Toggle({
    Name = "Kill Aura",

    Default = false,

    Callback = function(Value)
    _G.KillAuraFull = Value
end})
local Range = 500
local Delay = 2

Vocan = CurrentSection.Prehistoric:Toggle({
Name = "Auto Collect Dino Bones",

Default = false,

Callback = function(Value)
  _G.Prehis_DB = Value
end})

Vocan = CurrentSection.Prehistoric:Toggle({
Name = "Auto Collect Dragon Eggs",

Default = false,

Callback = function(Value)
  _G.Prehis_DE = Value; PrehisUser.DE = Value
end})
Toggle = CurrentSection.Prehistoric:Toggle({
Name = "Auto Reset When Complete Volcano",

Default = false,

Callback = function(Value)
  _G.ResetPH = Value
end})




-- ====================================================================
-- MIRAGE AND RACE
-- ====================================================================
CreateSection("Race", "Mirage Island")
local FullMOOn = CurrentSection.Race:Label({Name = tostring("FullMoon Status") .. (("") ~= "" and ("  " .. tostring("")) or "")})
local Ismirage = CurrentSection.Race:Label({Name = tostring("Mirage Island Status") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    while wait(0.2) do
        if workspace.Map:FindFirstChild("MysticIsland") or workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") then
            UpdateLabel(Ismirage, 'Mirage Island Status', "Mirage Island : True")
        else
            UpdateLabel(Ismirage, 'Mirage Island Status', "Mirage Island : False")
        end
    end
end)
spawn(function()
    while wait(0.2) do
        pcall(function()
            local moon8 = "http://www.roblox.com/asset/?id=9709150401"
            local moon7 = "http://www.roblox.com/asset/?id=9709150086"
            local moon6 = "http://www.roblox.com/asset/?id=9709149680"
            local moon5 = "http://www.roblox.com/asset/?id=9709149431"
            local moon4 = "http://www.roblox.com/asset/?id=9709149052"
            local moon3 = "http://www.roblox.com/asset/?id=9709143733"
            local moon2 = "http://www.roblox.com/asset/?id=9709139597"
            local moon1 = "http://www.roblox.com/asset/?id=9709135895"
            local moon = Getmoon()
            
            if moon == moon1 then
                UpdateLabel(FullMOOn, 'FullMoon Status', "Moon : 0 / 8")
            elseif moon == moon2 then
                UpdateLabel(FullMOOn, 'FullMoon Status', "Moon : 1 / 8")
            elseif moon == moon3 then
                UpdateLabel(FullMOOn, 'FullMoon Status', "Moon : 2 / 8")
            elseif moon == moon4 then
                UpdateLabel(FullMOOn, 'FullMoon Status', "Moon : 3 / 8 [ Next Night ]")
            elseif moon == moon5 then
                UpdateLabel(FullMOOn, 'FullMoon Status', "Moon : 4 / 8 [ Full Moon ]")
            elseif moon == moon6 then
                UpdateLabel(FullMOOn, 'FullMoon Status', "Moon : 5 / 8 [ Last Night ]")
            elseif moon == moon7 then
                UpdateLabel(FullMOOn, 'FullMoon Status', "Moon : 6 / 8")
            elseif moon == moon8 then
                UpdateLabel(FullMOOn, 'FullMoon Status', "Moon : 7 / 8")
            end
        end)
    end
end)

CurrentSection.Race:Toggle({
Name = "Auto Find Mirage Island",

Default = false,

Callback = function(Value)
  _G.FindMirage = Value
end})

CurrentSection.Race:Toggle({
    Name = "Esp Mirage Island",

    Default = false,

    Callback = function(Value)
        MirageIslandESP = Value
        if MirageIslandESP then
            task.spawn(function()
                while MirageIslandESP do
                    if UpdateIslandMirageESP then UpdateIslandMirageESP() end   -- never defined anywhere in this script
                    task.wait(1)
                end
            end)
        elseif UpdateIslandMirageESP then
            UpdateIslandMirageESP()
        end
    end
})

CurrentSection.Race:Toggle({
    Name = "Auto Tween To Mirage Island",

    Default = false,

    Callback = function(Value)
        _G.AutoMysticIsland = Value
    end
})

CurrentSection.Race:Toggle({
Name = "Auto Tween To Highest Point",

Default = false,

Callback = function(Value)
  _G.HighestMirage = Value
end})

CurrentSection.Race:Toggle({
Name = "Auto Collect Gear",

Default = false,

Callback = function(Value)
  _G.TPGEAR = Value
end})

CurrentSection.Race:Toggle({
Name = "Change Transparency can see",

Default = false,

Callback = function(Value)
  _G.can = Value
end})

CurrentSection.Race:Toggle({
Name = "Auto Tween Advanced Fruit Dealer",

Default = false,

Callback = function(Value)
  _G.Addealer = Value
end})

CurrentSection.Race:Toggle({
Name = "Auto Collect Mirage Chest",

Default = false,

Callback = function(Value)
  _G.FarmChestM = Value
end})

CurrentSection.Race:Toggle({
Name = "Auto Look At Moon",

Default = false,

Callback = function(Value)
  LookM = Value
end})

CurrentSection.Race:Toggle({
    Name = "Look Moon + Auto V3",

    Default = false,

    Callback = function(Value)
        LookMV3 = Value
    end
})

CurrentSection.Race:Button({
Name = "Talk With Stone",

Callback = function()
  replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress","Begin")
  replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress","Check")
  replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress","Teleport")
  replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress","Continue")
end})

-- =================
-- Race V2 And V3
-- =================
CreateSection("Race", "Races V2 And V3")
RaceMink = CurrentSection.Race:Toggle({
Name = "Auto Upgrade Mink",

Default = false,

Callback = function(Value)
  _G.Auto_Mink = Value
end})
RaceHuman = CurrentSection.Race:Toggle({
Name = "Auto Upgrade Human",

Default = false,

Callback = function(Value)
  _G.Auto_Human = Value
end})
RaceSky = CurrentSection.Race:Toggle({
Name = "Auto Upgrade Angel",

Default = false,

Callback = function(Value)
  _G.Auto_Skypiea = Value
end})
RaceFish = CurrentSection.Race:Toggle({
Name = "Auto Upgrade FishMan",

Default = false,

Callback = function(Value)
  _G.Auto_Fish = Value
end})

-- =================
-- Race V4
-- =================
CreateSection("Race", "Trial Race V4")
local CheckTier = CurrentSection.Race:Label({Name = tostring("Tiers V4 Status") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()
    pcall(function()
        while wait(0.2) do
            UpdateLabel(CheckTier, 'Tiers V4 Status', "Tiers - V4 : " .. " " .. plr.Data.Race.C.Value)
        end
    end)
end)

PullLv = CurrentSection.Race:Toggle({
Name = "Auto Pull Lever",

Default = false,

Callback = function(Value)
  _G.Lver = Value
end})

Train = CurrentSection.Race:Toggle({
Name = "Auto Train V4",

Default = false,

Callback = function(Value)
  _G.AcientOne = Value
end})

CurrentSection.Race:Button({
    Name = "Teleport to Temple of Time",

    Callback = function()
        local plr = game:GetService("Players").LocalPlayer
        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(28286.35546875, 14895.3017578125, 102.62469482421875)
        end

        if not game:GetService("Workspace").Map:FindFirstChild("Temple of Time") and World3 then
            local stash = game:GetService("ReplicatedStorage"):FindFirstChild("MapStash")
            if stash and stash:FindFirstChild("Temple of Time") then
                stash["Temple of Time"].Parent = workspace.Map
            end
        end
    end
})

CurrentSection.Race:Button({
Name = "Teleport to Ancient One",

Callback = function()
        local plr = game:GetService("Players").LocalPlayer
        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

        if hrp then
            hrp.CFrame = CFrame.new(28286.35546875, 14895.3017578125, 102.62469482421875)
        end

        if not game:GetService("Workspace").Map:FindFirstChild("Temple of Time") and World3 then
            local stash = game:GetService("ReplicatedStorage"):FindFirstChild("MapStash")
            if stash and stash:FindFirstChild("Temple of Time") then
                stash["Temple of Time"].Parent = workspace.Map
            end
        end
        
        task.wait(2)

        tween(CFrame.new(28981.552734375, 14888.4267578125, - 120.245849609375))
    end
})

CurrentSection.Race:Button({
Name = "Teleport to Ancient Clock",

Callback = function()
        local plr = game:GetService("Players").LocalPlayer
        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

        local pos1 = CFrame.new(28286.35546875, 14895.3017578125, 102.62469482421875)

        local pos2 = CFrame.new(29549, 15069, -88)

        if hrp then
            hrp.CFrame = pos1
        end

        task.delay(2, function()
            _tp(pos2)
        end)

        if not workspace.Map:FindFirstChild("Temple of Time") and World3 then
            local stash = game:GetService("ReplicatedStorage"):FindFirstChild("MapStash")
            if stash and stash:FindFirstChild("Temple of Time") then
                stash["Temple of Time"].Parent = workspace.Map
            end
        end
    end
})

Doors = CurrentSection.Race:Toggle({
Name = "Auto Teleport to Race Doors",

Default = false,

Callback = function(Value)
  _G.TPDoor = Value
end})

Trials = CurrentSection.Race:Toggle({
Name = "Auto Complete Trial Race",

Default = false,

Callback = function(Value)
  _G.Complete_Trials = Value
end})

AutoKill = CurrentSection.Race:Toggle({
Name = "Auto Kill Player After Trial",

Default = false,

Callback = function(Value)
  _G.Defeating = Value
end})




-- ====================================================================
-- STATS AND ESP
-- ====================================================================
CreateSection("Esp", "Stats")
StatusSelect = CurrentSection.Esp:Slider({
Name = "Stats Value",

Default = 10,

Min = 0,

Max = 1000,

Callback = function(Value)
  pSats = Value
end})
StatsUpg = CurrentSection.Esp:Toggle({
Name = "Auto Melee",

Default = false,

Callback = function(Value)
  _G.Auto_Melee = Value
end})
StatsUpg = CurrentSection.Esp:Toggle({
Name = "Auto Swords",

Default = false,

Callback = function(Value)
  _G.Auto_Sword = Value
end})
StatsUpg = CurrentSection.Esp:Toggle({
Name = "Auto Gun",

Default = false,

Callback = function(Value)
  _G.Auto_Gun = Value
end})
StatsUpg = CurrentSection.Esp:Toggle({
Name = "Auto Blox Fruit",

Default = false,

Callback = function(Value)
  _G.Auto_DevilFruit = Value
end})
StatsUpg = CurrentSection.Esp:Toggle({
Name = "Auto Defense",

Default = false,

Callback = function(Value)
  _G.Auto_Defense = Value
end})

-- =================
-- ESP
-- =================
CreateSection("Esp", "Esp")
CurrentSection.Esp:Toggle({
    Name = "Esp Berry",

    Default = false,

    Callback = function(Value)
        BerryEsp = Value
        if not Value then
            for _, v in ipairs(workspace:GetChildren()) do
                if v:IsA("Part") and v.Name:match("BerryEspPart_.*") then
                    v:Destroy()
                end
            end
        else
            task.spawn(function()
                while BerryEsp do
                    berriesEsp()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Player",

    Default = false,

    Callback = function(Value)
        PlayerEsp = Value
        if not Value then
            for _,v in next, game.Players:GetChildren() do
                pcall(function()
                    if not isnil(v.Character) and not isnil(v.Character.Head) then
                        if v.Character.Head:FindFirstChild('NameEsp'..Number) then
                            v.Character.Head:FindFirstChild('NameEsp'..Number):Destroy()
                        end
                    end
                end)
            end
        else
            task.spawn(function()
                while PlayerEsp do
                    EspPly()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Chest",

    Default = false,

    Callback = function(Value)
        ChestESP = Value
        if not Value then
            for _, Chest in ipairs(game:GetService("CollectionService"):GetTagged("_ChestTagged")) do
                local espAttachment = Chest:FindFirstChild("ChestEspAttachment")
                if espAttachment then
                    espAttachment:Destroy()
                end
            end
        else
            task.spawn(function()
                while ChestESP do
                    ChestEsp()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Fruit",

    Default = false,

    Callback = function(Value)
        DevilFruitESP = Value
        if not Value then
            for i,v in next, workspace:GetChildren() do
                pcall(function()
                    if v:FindFirstChild('Handle') and v.Handle:FindFirstChild('NameEsp'..Number) then
                        v.Handle:FindFirstChild('NameEsp'..Number):Destroy()
                    end
                end)
            end
        else
            task.spawn(function()
                while DevilFruitESP do
                    DevEsp()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Island",

    Default = false,

    Callback = function(Value)
        IslandESP = Value
        if not Value then
            for _,v in next, workspace["_WorldOrigin"].Locations:GetChildren() do
                pcall(function()
                    if v:FindFirstChild('NameEsp') then
                        v:FindFirstChild('NameEsp'):Destroy()
                    end
                end)
            end
        else
            task.spawn(function()
                while IslandESP do
                    LocationEsp()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Flower",

    Default = false,

    Callback = function(Value)
        FlowerESP = Value
        if not Value then
            for i,v in pairs(workspace:GetChildren()) do
                pcall(function()
                    if (v.Name == "Flower2" or v.Name == "Flower1") and v:FindFirstChild('NameEsp'..Number) then
                        v:FindFirstChild('NameEsp'..Number):Destroy()
                    end
                end)
            end
        else
            task.spawn(function()
                while FlowerESP do
                    flowerEsp()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Legendary Sword",

    Default = false,

    Callback = function(Value)
        LegenS = Value
        if not Value then
            if workspace:FindFirstChild("Lgd") then
                workspace:FindFirstChild("Lgd"):Destroy()
            end
        else
            task.spawn(function()
                while LegenS do
                    LegenSword()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Haki Color",

    Default = false,

    Callback = function(Value)
        ColorEsp = Value
        if not Value then
            if workspace:FindFirstChild("Gay") then
                workspace:FindFirstChild("Gay"):Destroy()
            end
        else
            task.spawn(function()
                while ColorEsp do
                    HakiClorEsp()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Gear",

    Default = false,

    Callback = function(Value)
        ESPGear = Value
        if not Value then
            local mystic = workspace.Map:FindFirstChild("MysticIsland")   -- nil until the island spawns; the UI calls this once at creation
            for _,v in pairs(mystic and mystic:GetDescendants() or {}) do
                pcall(function()
                    if v:FindFirstChild("NameEsp") then
                        v:FindFirstChild("NameEsp"):Destroy()
                    end
                end)
            end
        else
            task.spawn(function()
                while ESPGear do
                    gearEsp()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Sea Event Island",

    Default = false,

    Callback = function(Value)
        EspEventIsland = Value
        if not Value then
            for i, v in pairs(workspace._WorldOrigin.Locations:GetChildren()) do
                pcall(function()
                    if v:FindFirstChild("NameEsp") then
                        v:FindFirstChild("NameEsp"):Destroy()
                    end
                end)
            end
        else
            task.spawn(function()
                while EspEventIsland do
                    EventIslandEsp()
                    task.wait()
                end
            end)
        end
    end
})
CurrentSection.Esp:Toggle({
    Name = "Esp Advanced Dealer",

    Default = false,

    Callback = function(Value)
        advanEsp = Value
        if not Value then
            if workspace:FindFirstChild("Adv") then
                workspace:FindFirstChild("Adv"):Destroy()
            end
        else
            task.spawn(function()
                while advanEsp do
                    AdvanFruitEsp()
                    task.wait()
                end
            end)
        end
    end
})


-- ====================================================================
-- FRUIT AND RAID
-- ====================================================================
CreateSection("Raids", "Fruit")
local stockParagraph = CurrentSection.Raids:Label({Name = tostring("Stock Fruit") .. (("Loading...") ~= "" and ("  " .. tostring("Loading...")) or "")})
task.spawn(function()
    while task.wait(60) do
        pcall(function()
            UpdateLabel(stockParagraph, 'Stock Fruit', getFruitStock())
        end)
    end
end)
pcall(function()
    UpdateLabel(stockParagraph, 'Stock Fruit', getFruitStock())
end)

RandomFF = CurrentSection.Raids:Toggle({
Name = "Auto Random Fruit",

Default = false,

Callback = function(Value)
  _G.Random_Auto = Value
  _G.RandomFruitCooldown = nil
end})
local RandomFruitCooldown = nil

DropF = CurrentSection.Raids:Toggle({
Name = "Auto Drop Fruit",

Default = false,

Callback = function(Value)
  _G.DropFruit = Value
end})

StoredF = CurrentSection.Raids:Toggle({
Name = "Auto Store Fruit",

Default = false,

Callback = function(Value)
  _G.StoreF = Value
end})

TwF = CurrentSection.Raids:Toggle({
Name = "Auto Tween to Fruit",

Default = false,

Callback = function(Value)
  _G.TwFruits = Value
end})

BringF = CurrentSection.Raids:Toggle({
Name = "Auto Collect Fruit",

Default = false,

Callback = function(Value)
  _G.InstanceF = Value
end})

CurrentSection.Raids:Dropdown({
    Name = "Select Fruit Shop",

    Options = {
        "Rocket-Rocket", "Spin-Spin", "Blade-Blade", "Spring-Spring",
        "Bomb-Bomb", "Smoke-Smoke", "Spike-Spike", "Flame-Flame",
        "Ice-Ice", "Sand-Sand", "Dark-Dark", "Eagle-Eagle",
        "Diamond-Diamond", "Light-Light", "Rubber-Rubber", "Ghost-Ghost",
        "Magma-Magma", "Quake-Quake", "Buddha-Buddha", "Love-Love",
        "Creation-Creation", "Spider-Spider", "Sound-Sound", "Phoenix-Phoenix",
        "Portal-Portal", "Lightning-Lightning", "Pain-Pain", "Blizzard-Blizzard",
        "Gravity-Gravity", "T-Rex-T-Rex", "Mammoth-Mammoth", "Dough-Dough",
        "Shadow-Shadow", "Venom-Venom", "Gas-Gas", "Control-Control",
        "Spirit-Spirit", "Leopard-Leopard", "Yeti-Yeti", "Kitsune-Kitsune",
        "Dragon-Dragon"
    },

    Callback = function(Value)
        getgenv().SelectFruit = Value
    end
})

CurrentSection.Raids:Toggle({
    Name = "Auto Buy Fruit Shop",

    Default = false,

    Callback = function(Value)
        getgenv().AutoBuyFruitSniper = Value
    end
})

-- =================
-- Raid
-- =================
CreateSection("Raids", "Raid")
DungeonTables = {"Flame","Ice","Quake","Light","Dark","String","Rumble","Magma","Human: Buddha","Sand","Bird: Phoenix","Dough"}
Q = CurrentSection.Raids:Dropdown({
Name = "Select Chip",

Options = DungeonTables,

Callback = function(Value)
  _G.SelectChip = Value
end})

Q = CurrentSection.Raids:Toggle({
Name = "Auto Select Raid Chip",

Default = false,

Callback = function(Value)
  _G.AutoSelectDungeon = Value
end})

CurrentSection.Raids:Toggle({
    Name = "Get Fruit In Inventory Below 1M",

    Default = false,

    Callback = function(Value)
        getgenv().AutoGetFruit = Value
    end
})

AutoChipBeli = CurrentSection.Raids:Toggle({
    Name = "Auto Buy Chip",

    Default = false,

    Callback = function(Value)
    _G.AutoChipBeli = Value
end
})

AutoChipFruit = CurrentSection.Raids:Toggle({
    Name = "Auto Buy Chip Fruit",

    Default = false,

    Callback = function(Value)
    _G.AutoChipFruit = Value
end
})

StartR = CurrentSection.Raids:Toggle({
    Name = "Auto Start Raid",

    Default = false,

    Callback = function(Value)
        _G.Auto_StartRaid = Value
    end
})

Raiding = CurrentSection.Raids:Toggle({
    Name = "Auto Raid + Next Island",

    Default = false,

    Callback = function(Value)
        _G.Raiding = Value
    end
})

KillAuraRaid = CurrentSection.Raids:Toggle({
    Name = "Kill Aura (Island 4 & 5)",

    Default = false,

    Callback = function(Value)
        _G.KillAuraRaid = Value
    end
})

CurrentSection.Raids:Toggle({
Name = "Auto Awakening",

Default = false,

Callback = function(Value)

  _G.Auto_Awakener = Value

end})

CurrentSection.Raids:Toggle({
    Name = "Teleport To Lab",

    Default = false,

    Callback = function(Value)

        _G.TpLab = Value

        while _G.TpLab do
            wait()
            if _G.TpLab then
                if World2 and _G.TpLab then
                  _tp(CFrame.new(-6438.73535, 250.645355, -4501.50684))
                elseif World3 and _G.TpLab then
                  _tp(CFrame.new(-5046, 314, -2960));
                end
            end
        end

    end
})

-- =================
-- Law
-- =================
CreateSection("Raids", "Law")
CurrentSection.Raids:Button({
Name = "Buy Chip Law",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BlackbeardReward","Microchip","2")

end})

CurrentSection.Raids:Button({
Name = "Start Law",

Callback = function()

  fireclickdetector(workspace.Map.CircleIsland.RaidSummon.Button.Main.ClickDetector)

end})

CurrentSection.Raids:Toggle({
    Name = "Auto Buy Microchip Law",

    Default = false,

    Callback = function(Value)

        getgenv().AutoBuyMicrochipLaw = Value

    end
})

CurrentSection.Raids:Toggle({
    Name = "Auto Start Law",

    Default = false,

    Callback = function(Value)

        getgenv().AutoStartLawRaids = Value

    end
})

CurrentSection.Raids:Toggle({
Name = "Auto Kill Law",

Default = false,

Callback = function(Value)

  _G.AutoLawKak = Value

end})

-- =================
-- Dungeon
-- =================
CreateSection("Raids", "Dungeon")
CurrentSection.Raids:Toggle({
    Name = "Auto Dungeon",

    Default = false,

    Callback = function(Value)

        _G.AutoFarmDungeon = Value

    end
})
local FARM_RANGE = 5000
CurrentSection.Raids:Toggle({
    Name = "TP Exit (1)",

    Default = false,

    Callback = function(v)

        _G.TPFloor1 = v

    end
})
local tp1Done = false
CurrentSection.Raids:Toggle({
    Name = "TP Exit (2)",

    Default = false,

    Callback = function(v)

        _G.TPFloor2 = v

    end
})
local tp2Done = false
CurrentSection.Raids:Toggle({
    Name = "TP Exit (3)",

    Default = false,

    Callback = function(v)

        _G.TPFloor3 = v

    end
})
local tp3Done = false
CurrentSection.Raids:Toggle({
    Name = "TP Exit (4)",

    Default = false,

    Callback = function(v)

        _G.TPFloor4 = v

    end
})
local tp4Done = false



-- ====================================================================
-- LOCAL PLAYER
-- ====================================================================
CreateSection("Combat", "Combat")
local __indexPlayer = CurrentSection.Combat:Label({Name = tostring("All Players On Server") .. (("") ~= "" and ("  " .. tostring("")) or "")})
spawn(function()

    while wait(Sec) do
        pcall(function()
            local playerCount = #game:GetService("Players"):GetPlayers()
            if playerCount == 12 then
                UpdateLabel(__indexPlayer, 'All Players On Server', "All Players : " .. playerCount .. " / 12 [Max]")
            else
                UpdateLabel(__indexPlayer, 'All Players On Server', "All Players : " .. playerCount .. " / 12")
            end
        end)
    end

end)

local __AimBotTurn = CurrentSection.Combat:Label({Name = tostring("Aimbot Status") .. (("") ~= "" and ("  " .. tostring("")) or "")})
Checking_AimStatus = function()

    if _G.AimCam then
        return "Aimbot Camera"
    elseif _G.AimbotGun then
        return "Aimbot Guns"
    else
        return ""
    end

end
spawn(function()

    while wait(0.2) do
        pcall(function()
            if _G.AimMethod then
                if (_G.AimCam or _G.AimbotGun) then
                    UpdateLabel(__AimBotTurn, 'Aimbot Status', "Aimbot - " .. Checking_AimStatus() .. " : True")
                else
                    UpdateLabel(__AimBotTurn, 'Aimbot Status', "Aimbot - Skills : True")
                end
            else
                UpdateLabel(__AimBotTurn, 'Aimbot Status', "Aimbot - Skills : False")
            end
        end)
    end
end)

CurrentSection.Combat:Dropdown({
    Name = "Select Players",

    Options = PlrList,

    Callback = function(Value)

        _G.PlayersList = Value

    end
})

CurrentSection.Combat:Toggle({
    Name = "Teleport To Select Players",

    Default = false,

    Callback = function(Value)

        _G.TpPly = Value

    end
})

CurrentSection.Combat:Toggle({
    Name = "Spectate Select Players",

    Default = false,

    Callback = function(Value)

        SpectatePlys = Value

    end
})

CurrentSection.Combat:Dropdown({
    Name = "Select Aim Method",

    Options = {"Aim Player","Nearest Aim"},

    Callback = function(Value)

        ABmethod = Value

    end
})

CurrentSection.Combat:Toggle({
    Name = "Aimbot Method Skills",

    Default = false,

    Callback = function(Value)

        _G.AimMethod = Value

    end
})

CurrentSection.Combat:Toggle({
    Name = "Aimbot Camera Closet Players",

    Default = false,

    Callback = function(Value)

        _G.AimCam = Value

    end
})

-- =================
-- Quest Player
-- =================
CreateSection("Combat", "Quest Player")
CurrentSection.Combat:Button({
    Name = "Get player quest",

    Callback = function()

        pcall(function()
            game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("PlayerHunter")
        end)

    end
})

CurrentSection.Combat:Toggle({
    Name = "Auto Get Player Quest",

    Default = false,

    Callback = function(Value)

        _G.AutoReceivePlayerQuest = Value

    end
})

CurrentSection.Combat:Toggle({
    Name = "Auto Kill Player Quest",

    Default = false,

    Callback = function(Value)

        _G.AutoPlayerHunter = Value

        if not Value then Useskill = false end

    end
})

CurrentSection.Combat:Toggle({
    Name = "Auto Enable PvP",

    Default = false,

    Callback = function(Value)

        _G.AutoPvP = Value

    end
})

CurrentSection.Combat:Toggle({
    Name = "Auto Safe Mode",

    Default = false,

    Callback = function(Value)

        _G.SafeMode = Value

    end
})

-- =================
-- Local Player Setting
-- =================
CreateSection("Combat", "Local Player Setting")

CurrentSection.Combat:Toggle({
    Name = "Enable Fly",

    Default = false,

    Callback = function(Value)
        toggleFly(Value)
    end
})

CurrentSection.Combat:Slider({
    Name = "Speed Fly Mode",

    Min = 10,

    Max = 200,

    Default = 50,

    Callback = function(Value)
        updateFlySpeed(Value)
    end
})

CurrentSection.Combat:Toggle({
    Name = "Dash No Cooldown",

    Default = false,

    Callback = function(Value)

        getgenv().DodgeNoCD = Value

    end
})

CurrentSection.Combat:Toggle({
    Name = "Instance Mink V3 [ INF ]",

    Default = false,

    Callback = function(Value)

        InfAblities = Value

    end
})

CurrentSection.Combat:Toggle({
    Name = "Instance Energy [ INF ]",

    Default = false,

    Callback = function(Value)

        infEnergy = Value

        if Value then
            getInfinity_Ability("Energy", infEnergy)
        end

    end
})

CurrentSection.Combat:Toggle({
    Name = "Instance Soru [ INF ]",

    Default = false,

    Callback = function(Value)

        _G.InfSoru = Value

        if Value then
            getInfinity_Ability("Soru", _G.InfSoru)
        end

    end
})

CurrentSection.Combat:Toggle({
    Name = "Instance Observation Range [ INF ]",

    Default = false,

    Callback = function(Value)

        _G.InfiniteObRange = Value

        if Value then
            getInfinity_Ability("Observation", _G.InfiniteObRange)
        end

    end
})

CurrentSection.Combat:Toggle({
    Name = "Ignore Same Teams",

    Default = false,

    Callback = function(Value)

        _G.NoAimTeam = Value

    end
})

CurrentSection.Combat:Toggle({
    Name = "Accept Allies",

    Default = false,

    Callback = function(Value)

        _G.AcceptAlly = Value

    end
})




-- ====================================================================
-- TELEPORT
-- ====================================================================
CreateSection("Travel", "Sea")
CurrentSection.Travel:Button({
Name = "Travel Sea 1",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("TravelMain")

end})
CurrentSection.Travel:Button({
Name = "Travel Sea 2",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")

end})
CurrentSection.Travel:Button({
Name = "Travel Sea 3",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("TravelZou")

end})

-- =================
-- Island
-- =================
CreateSection("Travel", "Island")
Location = {}
for i,v in pairs(workspace["_WorldOrigin"].Locations:GetChildren()) do  

  table.insert(Location ,v.Name)

end
Travelllll = CurrentSection.Travel:Dropdown({
Name = "Select Island",

Options = Location,

Callback = function(Value)

  _G.Island = Value

end})

GoIsland = CurrentSection.Travel:Toggle({
Name = "Auto Teleport",

Default = false,

Callback = function(Value)

  _G.Teleport = Value

  if Value then
    for i,v in pairs(workspace["_WorldOrigin"].Locations:GetChildren()) do
      if v.Name == _G.Island then
        repeat wait()
	     _tp(v.CFrame * CFrame.new(0, 30, 0)) 
        until not _G.Teleport or Root.CFrame == v.CFrame
      end
    end
  end

end
})

-- =================
-- Portal
-- =================
CreateSection("Travel", "Portal")
if World1 then

  Location_Portal = {

    "Sky",

    "UnderWater"

  }

elseif World2 then

  Location_Portal = {

    "SwanRoom",

    "Cursed Ship"

  }

elseif World3 then

  Location_Portal = {

    "Castle On The Sea",

    "Mansion Cafe",

    "Hydra Teleport",

    "Canvendish Room",

    "Temple of Time"

  }

end
PortalTP = CurrentSection.Travel:Dropdown({
Name = "Select Portal",

Options = Location_Portal,

Callback = function(Value)

  _G.Island_PT = Value

end})

CurrentSection.Travel:Button({
Name = "Teleport Portal",

Callback = function()

  if _G.Island_PT == "Sky" then
    replicated.Remotes.CommF_:InvokeServer("requestEntrance",Vector3.new(-7894, 5547, -380))
  elseif _G.Island_PT == "UnderWater" then
    replicated.Remotes.CommF_:InvokeServer("requestEntrance",Vector3.new(61163, 11, 1819))
  elseif _G.Island_PT == "SwanRoom" then
    replicated.Remotes.CommF_:InvokeServer("requestEntrance",Vector3.new(2285, 15, 905))
  elseif _G.Island_PT == "Cursed Ship" then
    replicated.Remotes.CommF_:InvokeServer("requestEntrance",Vector3.new(923, 126, 32852))
  elseif _G.Island_PT == "Castle On The Sea" then
    replicated.Remotes.CommF_:InvokeServer("requestEntrance",Vector3.new(-5097.93164, 316.447021, -3142.66602, -0.405007899, -4.31682743e-08, 0.914313197, -1.90943332e-08, 1, 3.8755779e-08, -0.914313197, -1.76180437e-09, -0.405007899))
  elseif _G.Island_PT == "Mansion Cafe" then
    replicated.Remotes.CommF_:InvokeServer("requestEntrance",Vector3.new(-12471.169921875, 374.94024658203, -7551.677734375))
  elseif _G.Island_PT == "Hydra Teleport" then
    replicated.Remotes.CommF_:InvokeServer("requestEntrance",Vector3.new(5643.45263671875, 1013.0858154296875, -340.51025390625))
  elseif _G.Island_PT == "Canvendish Room" then
    replicated.Remotes.CommF_:InvokeServer("requestEntrance",Vector3.new(5314.54638671875, 22.562219619750977, -127.06755065917969))
  elseif _G.Island_PT == "Temple of Time" then
    replicated.Remotes.CommF_:InvokeServer("requestEntrance",Vector3.new(28310.0234, 14895.1123, 109.456741, -0.469690144, -2.85620132e-08, -0.882831335, -3.23509219e-08, 1, -1.51411736e-08, 0.882831335, 2.14487486e-08, -0.469690144))
  end

end})

-- =================
-- NPC
-- =================
CreateSection("Travel", "NPC")
for _, v in pairs(replicated.NPCs:GetChildren()) do table.insert(NPCList, v.Name)end
NPCsPos = CurrentSection.Travel:Dropdown({
Name = "Select NPC",

Options = NPCList,

Callback = function(Value)

  NPClist = Value

end})
GoNPCs = CurrentSection.Travel:Toggle({
Name = "Tween to NPC",

Default = false,

Callback = function(Value)

  _G.TPNpc = Value

end})



-- ====================================================================
-- SHOPPING
-- ====================================================================
CreateSection("Shop", "Shop")
CurrentSection.Shop:Button({
Name = "Buy Buso",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyHaki","Buso")

end})

CurrentSection.Shop:Button({
Name = "Buy Geppo",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyHaki","Geppo")

end})

CurrentSection.Shop:Button({
Name = "Buy Soru",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyHaki","Soru")

end})

CurrentSection.Shop:Button({
Name = "Buy Ken",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("KenTalk","Buy")

end})

-- =================
-- Fighting Style
-- =================
CreateSection("Shop", "Fighting Style")
CurrentSection.Shop:Button({
Name = "Buy Black Leg",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyBlackLeg")

end})
CurrentSection.Shop:Button({
Name = "Buy Electro",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyElectro")

end})
CurrentSection.Shop:Button({
Name = "Buy Fishman Karate",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyFishmanKarate")

end})
CurrentSection.Shop:Button({
Name = "Buy DragonClaw",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BlackbeardReward","DragonClaw","2")

end})
CurrentSection.Shop:Button({
Name = "Buy Superhuman",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuySuperhuman")

end})
CurrentSection.Shop:Button({
Name = "Buy Death Step",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyDeathStep")

end})
CurrentSection.Shop:Button({
Name = "Buy Sharkman Karate",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuySharkmanKarate")

end})
CurrentSection.Shop:Button({
Name = "Buy ElectricClaw",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyElectricClaw")

end})
CurrentSection.Shop:Button({
Name = "Buy DragonTalon",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyDragonTalon")

end})
CurrentSection.Shop:Button({
Name = "Buy Godhuman",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyGodhuman")

end})
CurrentSection.Shop:Button({
Name = "Buy SanguineArt",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuySanguineArt")

end})

-- =================
-- Accessories
-- =================
CreateSection("Shop", "Accessories")
CurrentSection.Shop:Button({
Name = "Buy Tomoe Ring",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Tomoe Ring")

end})
CurrentSection.Shop:Button({
Name = "Buy Black Cape",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Black Cape")

end})
CurrentSection.Shop:Button({
Name = "Buy Swordsman Hat",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Swordsman Hat")

end})
CurrentSection.Shop:Button({
Name = "Buy Bizarre Rifle",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("Ectoplasm","Buy", 1)

end})
CurrentSection.Shop:Button({
Name = "Buy Ghoul Mask",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("Ectoplasm","Buy", 2)

end})

-- =================
-- Weapon
-- =================
CreateSection("Shop", "Weapon")
CurrentSection.Shop:Button({
Name = "Buy Cutlass",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Cutlass")

end})
CurrentSection.Shop:Button({
Name = "Buy Katana",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Katana")

end})
CurrentSection.Shop:Button({
Name = "Buy Iron Mace",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Iron Mace")

end})
CurrentSection.Shop:Button({
Name = "Buy Duel Katana",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Duel Katana")

end})
CurrentSection.Shop:Button({
Name = "Buy Triple Katana",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Triple Katana")

end})
CurrentSection.Shop:Button({
Name = "Buy Pipe",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Pipe")

end})
CurrentSection.Shop:Button({
Name = "Buy Dual-Headed Blade",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Dual-Headed Blade")

end})
CurrentSection.Shop:Button({
Name = "Buy Bisento",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Bisento")

end})
CurrentSection.Shop:Button({
Name = "Buy Soul Cane",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Soul Cane")

end})
CurrentSection.Shop:Button({
Name = "Buy Slingshot",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Slingshot")

end})
CurrentSection.Shop:Button({
Name = "Buy Musket",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Musket")

end})
CurrentSection.Shop:Button({
Name = "Buy Dual Flintlock",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Dual Flintlock")

end})
CurrentSection.Shop:Button({
Name = "Buy Flintlock",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Flintlock")

end})
CurrentSection.Shop:Button({
Name = "Buy Refined Flintlock",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Refined Flintlock")

end})
CurrentSection.Shop:Button({
Name = "Buy Cannon",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BuyItem","Cannon")

end})
CurrentSection.Shop:Button({
Name = "Buy Kabucha",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BlackbeardReward","Slingshot","2")

end})

-- =================
-- Fragment
-- =================
CreateSection("Shop", "Fragment")
CurrentSection.Shop:Button({
Name = "Buy Refund Stats",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BlackbeardReward","Refund","2")

end})
CurrentSection.Shop:Button({
Name = "Buy Reroll Race",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("BlackbeardReward","Reroll","2")

end})
CurrentSection.Shop:Button({
Name = "Buy Ghoul Race",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("Ectoplasm"," Change", 4)

end})
CurrentSection.Shop:Button({
Name = "Buy Cyborg Race (2.5k)",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("CyborgTrainer"," Buy")

end})
CurrentSection.Shop:Button({
    Name = "Buy Draco Race",

    Callback = function()

        _tp(CFrame.new(5814.42724609375, 1208.3267822265625, 884.5785522460938))

        local targetPosition = Vector3.new(5814.42724609375, 1208.3267822265625, 884.5785522460938)

        local character = player.Character or player.CharacterAdded:Wait()

        repeat wait()
        until (character.HumanoidRootPart.Position - targetPosition).Magnitude < 1

        local args = {
          [1] = {
                ["NPC"] = "Dragon Wizard",
                ["Command"] = "DragonRace"
            }

        }

        game:GetService("ReplicatedStorage").Modules.Net:FindFirstChild("RF/InteractDragonQuest"):InvokeServer(unpack(args))

    end
})



-- ====================================================================
-- MISC
-- ====================================================================
CreateSection("Misc", "Server")
CurrentSection.Misc:Button({
  Name = "Redeem All Codes",

  Callback = function()
      local codes = {
          "LIGHTNINGABUSE","1LOSTADMIN","ADMINFIGHT","GIFTING_HOURS","NOMOREHACK",
          "BANEXPLOIT","WildDares","BossBuild","GetPranked","EARN_FRUITS",
          "SUB2GAMERROBOT_RESET1","KITT_RESET","Bignews","CHANDLER","Fudd10",
          "fudd10_v2","Sub2UncleKizaru","FIGHT4FRUIT","kittgaming","TRIPLEABUSE",
          "Sub2CaptainMaui","Sub2Fer999","Enyu_is_Pro","Magicbus","JCWK",
          "Starcodeheo","Bluxxy","SUB2GAMERROBOT_EXP1","Sub2NoobMaster123",
          "Sub2Daigrock","Axiore","TantaiGaming","StrawHatMaine","Sub2OfficialNoobie",
          "TheGreatAce","JULYUPDATE_RESET","ADMINHACKED","SEATROLLING","24NOADMIN",
          "ADMIN_TROLL","NEWTROLL","SECRET_ADMIN","staffbattle","NOEXPLOIT",
          "NOOB2ADMIN","CODESLIDE","fruitconcepts","krazydares"
      }

      local ReplicatedStorage = game:GetService("ReplicatedStorage")
      local RemotesFolder = ReplicatedStorage:WaitForChild("Remotes")
      local RedeemRemote = RemotesFolder:FindFirstChild("Redeem")

      if not RedeemRemote then
          return
      end

      for _, code in ipairs(codes) do
          task.wait(0)
          pcall(function()
              if RedeemRemote.InvokeServer then
                  RedeemRemote:InvokeServer(code)
              else
                  RedeemRemote:FireServer(code)
              end
          end)
      end
  end
})

CurrentSection.Misc:Button({
Name = "Rejoin Server",

Callback = function()

  game:GetService("TeleportService"):Teleport(game.PlaceId, game.Players.LocalPlayer)

end})

CurrentSection.Misc:Button({
    Name = "Hop Server",

    Callback = function()
        task.spawn(function()
            local HttpService = game:GetService("HttpService")
            local TeleportService = game:GetService("TeleportService")
            local PlaceId = game.PlaceId
            local Players = game:GetService("Players")

            local success, servers = pcall(function()
                local url = "https://games.roblox.com/v1/games/"..PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
                local response = game:HttpGet(url)
                return HttpService:JSONDecode(response).data
            end)

            if success and servers then
                local targetServer
                for _, s in pairs(servers) do
                    if s.playing < s.maxPlayers then
                        targetServer = s.id
                    end
                end

                if targetServer then
                    pcall(function()
                        TeleportService:TeleportToPlaceInstance(PlaceId, targetServer, Players.LocalPlayer)
                    end)
                end
            end
        end)
    end
})

CurrentSection.Misc:Button({
Name = "Hop to Lowest Players",

Callback = function()

  local Http = game:GetService("HttpService")

  local TPS = game:GetService("TeleportService")

  local Api = "https://games.roblox.com/v1/games/"

  local _place = game.PlaceId

  local _servers = Api.._place.."/servers/Public?sortOrder=Asc&limit=100"

   local Server, Next; repeat
   local Servers = ListServers(Next)
   Server = Servers.data[1]
   Next = Servers.nextPageCursor
  until Server

  TPS:TeleportToPlaceInstance(_place,Server.id,plr)

end})

CurrentSection.Misc:Button({
Name = "Hop to Lowest Pings Server",

Callback = function()

local HTTPService = game:GetService("HttpService")

local TeleportService = game:GetService("TeleportService")

local StatsService = game:GetService("Stats")

  local placeId = game.PlaceId

  local serverLimit = 100

  local servers = fetchServersData(placeId, serverLimit)

  if not servers then return end

  local lowestPingServer = servers[1]

  for _, server in pairs(servers) do
    if server["ping"] < lowestPingServer["ping"] and server.maxPlayers > server.playing then
      lowestPingServer = server
    end
  end

  local commonLoadTime = 0.5

  task.wait(commonLoadTime)

  local pingThreshold = 100

  local serverStats = StatsService.Network.ServerStatsItem

  local dataPing = serverStats["Data Ping"]:GetValueString()

  local pingValue = tonumber(dataPing:match("(%d+)"))

  if pingValue >= pingThreshold then
    TeleportService:TeleportToPlaceInstance(placeId, lowestPingServer.id)
  else
  end

end})

CurrentSection.Misc:Textbox({
    Name = "Input Job Id",

    Placeholder = "Job ID",

    Callback = function(Value)

        getgenv().Job = Value

    end
})

CurrentSection.Misc:Button({
    Name = "Teleport Job ID",

    Callback = function()

        if getgenv().Job and getgenv().Job ~= "" then
            game:GetService("TeleportService")
                :TeleportToPlaceInstance(
                    game.PlaceId,
                    getgenv().Job,
                    game.Players.LocalPlayer
                )
        end

    end
})

CurrentSection.Misc:Button({
Name = "Copy Job ID",

Callback = function()

  setclipboard(tostring(game.JobId))

end})

-- =================
-- GUI
-- =================
CreateSection("Misc", "GUI")
CurrentSection.Misc:Button({
Name = "Open Awakenings Expert",

Callback = function()

  plr.PlayerGui.Main.AwakeningToggler.Visible = true

end})
CurrentSection.Misc:Button({
Name = "Open Title Selection",

Callback = function()

  replicated.Remotes.CommF_:InvokeServer("getTitles",true)

  plr.PlayerGui.Main.Titles.Visible = true

end})
DisbleChat = CurrentSection.Misc:Toggle({
Name = "Disable Chat GUI",

Default = false,

Callback = function(Value)

  _G.Rechat = Value

  if  _G.Rechat == true then
    local StarterGui = game:GetService('StarterGui')
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)    
  elseif _G.chat == false then
    local StarterGui = game:GetService('StarterGui')
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)    
  end

end
})
DisbleLeaderB = CurrentSection.Misc:Toggle({
Name = "Disable Leader Board GUI",

Default = false,

Callback = function(Value)

  ReLeader = Value

  if ReLeader == true then
    local StarterGui = game:GetService('StarterGui')
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)   
  elseif ReLeader == false then
    local StarterGui = game:GetService('StarterGui')
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)   
  end

end
})

-- =================
-- Boost FPS
-- =================
CreateSection("Misc", "Boost FPS")
rtxM = CurrentSection.Misc:Toggle({
Name = "Turn on RTX Mode",

Default = false,

Callback = function(Value)

  _G.RTXMode = Value

  local a = game.Lighting

  local c = Instance.new("ColorCorrectionEffect", a)

  local e = Instance.new("ColorCorrectionEffect", a)

  OldAmbient = a.Ambient

  OldBrightness = a.Brightness

  OldColorShift_Top = a.ColorShift_Top

  OldBrightnessc = c.Brightness

  OldContrastc = c.Contrast

  OldTintColorc = c.TintColor

  OldTintColore = e.TintColor    

  if not _G.RTXMode then return end

  while _G.RTXMode do wait()
    a.Ambient = Color3.fromRGB(33, 33, 33)
    a.Brightness = 0.3
    c.Brightness = 0.176
    c.Contrast = 0.39
    c.TintColor = Color3.fromRGB(217, 145, 57)
    game.Lighting.FogEnd = 999
    if not plr.Character.HumanoidRootPart:FindFirstChild("PointLight") then
      local a2 = Instance.new("PointLight")
      a2.Parent = plr.Character.HumanoidRootPart
      a2.Range = 15
      a2.Color = Color3.fromRGB(217, 145, 57)
    end
    if not _G.RTXMode then
      a.Ambient = OldAmbient
      a.Brightness = OldBrightness
      a.ColorShift_Top = OldColorShift_Top
      c.Contrast = OldContrastc
      c.Brightness = OldBrightnessc
      c.TintColor = OldTintColorc
      e.TintColor = OldTintColore
      game.Lighting.FogEnd = 2500
      plr.Character.HumanoidRootPart:FindFirstChild("PointLight"):Destroy()
    end
  end

end
})
CurrentSection.Misc:Button({
Name = "Turn on Fast Mode",

Callback = function()

  for _,zx in next, workspace:GetDescendants() do
  if table.find(Past, zx.ClassName) then  zx.Material = "Plastic" end
  end

end})
CurrentSection.Misc:Button({
Name = "Turn on Low CPU",

Callback = function()

  LowCpu()

end})
CurrentSection.Misc:Button({
Name = "Remove Sky Fog",

Callback = function()

  if Lighting:FindFirstChild("LightingLayers") then Lighting.LightingLayers:Destroy() end

  if Lighting:FindFirstChild("SeaTerrorCC") then Lighting.SeaTerrorCC:Destroy() end

  if Lighting:FindFirstChild("FantasySky") then Lighting.FantasySky:Destroy() end

end})

-- =================
-- Other
-- =================
CreateSection("Misc", "Other")
CurrentSection.Misc:Button({
Name = "Rain Fruits (Client)",

Callback = function()

  for i, v in pairs(game:GetObjects("rbxassetid://14759368201")[1]:GetChildren()) do
    v.Parent = game.Workspace.Map
    v:MoveTo(plr.Character.PrimaryPart.Position + Vector3.new(math.random(-50, 50), 100, math.random(-50, 50)))
    if v.Fruit:FindFirstChild("AnimationController") then
      v.Fruit:FindFirstChild("AnimationController"):LoadAnimation(v.Fruit:FindFirstChild("Idle")):Play()
    end
    v.Handle.Touched:Connect(function(otherPart)
      if otherPart.Parent == plr.Character then
        v.Parent = plr.Backpack
        plr.Character.Humanoid:EquipTool(v)
      end
    end)
  end

end})
briggt1 = CurrentSection.Misc:Toggle({
Name = "Turn on Full Bright",

Default = false,

Callback = function(Value)

  bright = Value

  if Value == true then
    Lighting.Ambient = Color3.new(1, 1, 1)
    Lighting.ColorShift_Bottom = Color3.new(1, 1, 1)
    Lighting.ColorShift_Top = Color3.new(1, 1, 1)
  else
    Lighting.Ambient = Color3.new(0, 0, 0)
    Lighting.ColorShift_Bottom = Color3.new(0, 0, 0)
    Lighting.ColorShift_Top = Color3.new(0, 0, 0)
  end  

end
})

CurrentSection.Misc:Button({
Name = "Turn on increase Boats",

Callback = function()

  for _, v in pairs(workspace.Boats:GetDescendants()) do
    if table.find(ListSeaBoat, v.Name) and tostring(v.Owner.Value) == tostring(plr.Name) then              
      v.VehicleSeat.MaxSpeed = 350
      v.VehicleSeat.Torque = 0.2
      v.VehicleSeat.TurnSpeed = 5
      v.VehicleSeat.HeadsUpDisplay = true
    end
  end

end})

CurrentSection.Misc:Button({
Name = "Set Pirate Team",

Callback = function()

  Pirates()

end})
CurrentSection.Misc:Button({
Name = "Set Marine Team",

Callback = function()

  Marines()

end})
UnPortal = CurrentSection.Misc:Toggle({
Name = "Unlock All Portals",

Default = false,

Callback = function(Value)

  _G.PortalUnLock = Value

end})

HakiSt = {"State 0","State 1","State 2","State 3","State 4","State 5"}
HakiStat = CurrentSection.Misc:Dropdown({
Name = "Select Haki States",

Options = HakiSt,

Callback = function(Value)

  _G.SelectStateHaki = Value

end})
CurrentSection.Misc:Button({
Name = "ChangeBusoStage",

Callback = function()

  if _G.SelectStateHaki == "State 0" then
    replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage",0)
  elseif _G.SelectStateHaki == "State 1" then
    replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage",1)
  elseif _G.SelectStateHaki == "State 2" then
    replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage",2)
  elseif _G.SelectStateHaki == "State 3" then
    replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage",3)
  elseif _G.SelectStateHaki == "State 4" then
    replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage",4)
  elseif _G.SelectStateHaki == "State 5" then
    replicated.Remotes.CommF_:InvokeServer("ChangeBusoStage",5)
  end

end})

DayN = CurrentSection.Misc:Dropdown({
Name = "Select Time",

Options = {"Day", "Night"},

Default = Day,

Callback = function(Value)

  _G.SelectDN = Value

end})
dayornight = CurrentSection.Misc:Toggle({
Name = "Turn on Time",

Default = false,

Callback = function(Value)

  _G.daylightN = Value

end})
walkWater = CurrentSection.Misc:Toggle({
Name = "Turn on Walk on Water",

Default = true,

Callback = function(Value)

  _G.WalkWater_Part = Value

  if _G.WalkWater_Part then
    game:GetService("Workspace").Map["WaterBase-Plane"].Size = Vector3.new(1000, 112, 1000)
  else
    game:GetService("Workspace").Map["WaterBase-Plane"].Size = Vector3.new(1000, 80, 1000)
  end

end
})
iceWalk = CurrentSection.Misc:Toggle({
Name = "Turn on Ice Walk",

Default = false,

Callback = function(Value)

  _G.WalkWater = Value

end})
Window:Notify({
  Text = "Watermelon Hub comeback",
  Duration = 5
})
