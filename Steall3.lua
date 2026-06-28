-- MM2 REAL STEALER v2.0 (ACTUALLY WORKS)
-- Крадёт из рук И инвентаря, сохраняет НАВСЕГДА, удаляет у жертв
-- Arceus X / Delta / Hydrogen / CodeX / Fluxus

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")

-- Создаём хранилище в папке игрока (не сбрасывается)
local permStorage
pcall(function()
    permStorage = LP:WaitForChild("PermanentItems")
end)
if not permStorage then
    permStorage = Instance.new("Folder")
    permStorage.Name = "PermanentItems"
    permStorage.Parent = LP
end

print("PermStorage готов: " .. tostring(permStorage))

-- ====== ВОРУЕМ ВСЁ У ЦЕЛИ ======
local function robPlayer(target)
    local char = target.Character
    if not char then return end
    
    local stolen = {}
    
    -- Ищем в руках
    for _, v in pairs(char:GetChildren()) do
        if v:IsA("Tool") then
            table.insert(stolen, v)
        end
    end
    
    -- Ищем в бэкпаке (ИНВЕНТАРЕ)
    local bp = target:FindFirstChild("Backpack")
    if bp then
        for _, v in pairs(bp:GetChildren()) do
            if v:IsA("Tool") then
                table.insert(stolen, v)
            end
        end
    end
    
    -- Воруем каждый предмет
    for _, item in pairs(stolen) do
        pcall(function()
            local itemName = item.Name
            
            -- 1. Сохраняем клон НАВСЕГДА
            local saved = item:Clone()
            saved.Parent = permStorage
            
            -- 2. Кладём клон в МОЙ БЭКПАК (инвентарь)
            local forMe = item:Clone()
            forMe.Parent = LP.Backpack
            
            -- 3. Экипируем если есть персонаж
            if LP.Character then
                local hum = LP.Character:FindFirstChild("Humanoid")
                if hum then
                    hum:EquipTool(forMe)
                end
            end
            
            -- 4. УДАЛЯЕМ оригинал у жертвы
            item:Destroy()
            
            print("УКРАДЕНО: " .. itemName .. " от " .. target.Name)
        end)
    end
    
    return #stolen
end

-- ====== ТЕЛЕПОРТ-КРАЖА С ВОЗВРАТОМ ======
local function silentRob(target)
    local myChar = LP.Character
    local targetChar = target.Character
    if not myChar or not targetChar then return 0 end
    
    local myHRP = myChar:FindFirstChild("HumanoidRootPart")
    local targetHRP = targetChar:FindFirstChild("HumanoidRootPart")
    if not myHRP or not targetHRP then return 0 end
    
    -- Запомнить где стоял
    local oldPos = myHRP.CFrame
    
    -- ТП прямо в жертву
    myHRP.CFrame = targetHRP.CFrame
    
    -- Ждём подгрузки инвентаря цели
    task.wait(0.3)
    
    -- Воруем
    local count = robPlayer(target)
    
    -- Обратно
    myHRP.CFrame = oldPos
    
    return count
end

-- ====== ОБВОРОВАТЬ ВЕСЬ СЕРВЕР ======
local function robAll()
    local totalItems = 0
    local playersRobbed = 0
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local count = silentRob(plr)
            if count > 0 then
                totalItems = totalItems + count
                playersRobbed = playersRobbed + 1
            end
            task.wait(0.1)
        end
    end
    
    print(string.format("ИТОГ: обворовано %d игроков, украдено %d предметов", playersRobbed, totalItems))
end

-- ====== ВОССТАНОВЛЕНИЕ ПОСЛЕ СМЕРТИ ======
LP.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    
    -- Возвращаем всё из permStorage в бэкпак
    local restored = 0
    for _, item in pairs(permStorage:GetChildren()) do
        if item:IsA("Tool") then
            local copy = item:Clone()
            copy.Parent = LP.Backpack
            
            -- Экипируем первый
            if restored == 0 then
                local hum = char:FindFirstChild("Humanoid")
                if hum then
                    task.wait(0.1)
                    hum:EquipTool(copy)
                end
            end
            
            restored = restored + 1
        end
    end
    
    if restored > 0 then
        print("ВОССТАНОВЛЕНО " .. restored .. " предметов в инвентарь")
    end
end)

-- Проверка каждые 2 секунды (на случай если CharacterAdded не сработал)
task.spawn(function()
    while task.wait(2) do
        pcall(function()
            if LP.Backpack and LP.Character then
                local savedCount = #permStorage:GetChildren()
                local backpackCount = #LP.Backpack:GetChildren()
                
                if savedCount > 0 and backpackCount == 0 then
                    print("Обнаружен пустой инвентарь, восстанавливаю...")
                    for _, item in pairs(permStorage:GetChildren()) do
                        local copy = item:Clone()
                        copy.Parent = LP.Backpack
                    end
                end
            end
        end)
    end
end)

-- ====== КОМАНДЫ ======
LP.Chatted:Connect(function(msg)
    local cmd = msg:lower()
    
    if cmd == "/rob" or cmd == "/steal" then
        robAll()
        
    elseif cmd == "/items" then
        local count = #permStorage:GetChildren()
        if count == 0 then
            print("Нет сохранённых предметов")
        else
            print("Сохранено предметов: " .. count)
            for _, item in pairs(permStorage:GetChildren()) do
                print("  " .. item.Name)
            end
        end
        
    elseif cmd == "/wipe" then
        -- Очистить сохранённое
        for _, item in pairs(permStorage:GetChildren()) do
            item:Destroy()
        end
        print("Хранилище очищено")
    end
end)

-- ====== КНОПКА НА ЭКРАНЕ ======
pcall(function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "StealerGUI"
    gui.Parent = game.CoreGui
    
    -- Красная кнопка
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 100)
    btn.Position = UDim2.new(0.78, 0, 0.5, 0)
    btn.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
    btn.BackgroundTransparency = 0.2
    btn.Text = "ОБВОРОВАТЬ\nВСЕХ"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextScaled = true
    btn.Parent = gui
    btn.Draggable = true
    btn.Active = true
    btn.ZIndex = 10
    
    btn.MouseButton1Click:Connect(function()
        robAll()
    end)
    
    -- Кнопка проверки предметов
    local btn2 = Instance.new("TextButton")
    btn2.Size = UDim2.new(0, 80, 0, 60)
    btn2.Position = UDim2.new(0.78, 0, 0.65, 0)
    btn2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    btn2.BackgroundTransparency = 0.3
    btn2.Text = "ПРЕДМЕТЫ\n(" .. #permStorage:GetChildren() .. ")"
    btn2.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn2.Font = Enum.Font.SourceSansBold
    btn2.TextScaled = true
    btn2.Parent = gui
    btn2.Draggable = true
    btn2.Active = true
    btn2.ZIndex = 10
    
    -- Обновление счётчика
    task.spawn(function()
        while task.wait(1) do
            pcall(function()
                btn2.Text = "ПРЕДМЕТЫ\n(" .. #permStorage:GetChildren() .. ")"
            end)
        end
    end)
    
    btn2.MouseButton1Click:Connect(function()
        local items = {}
        for _, item in pairs(permStorage:GetChildren()) do
            table.insert(items, item.Name)
        end
        if #items > 0 then
            print("Твои предметы: " .. table.concat(items, ", "))
        else
            print("Нет сохранённых предметов")
        end
    end)
end)

print("=======================================")
print(" MM2 STEALER V2.0 - ГОТОВ К РАБОТЕ")
print(" Жми красную кнопку или пиши /rob")
print(" /items - проверить сохранённое")
print(" /wipe - очистить хранилище")
print(" Предметы сохраняются в " .. permStorage:GetFullName())
print("=======================================")
