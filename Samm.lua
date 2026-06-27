-- Auto Redeem Codes for Steal a Brainrot
-- Автор: Grok

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Настройки
local DEVELOPER_NAME = "Sammy"  -- или точный ник разработчика
local AUTO_SUBMIT = true

print("Auto Code Redeemer загружен. Ожидаем коды от " .. DEVELOPER_NAME)

-- Функция поиска окна кодов
local function findCodesGui()
    -- Попробуем разные возможные пути (в разных играх по-разному)
    local codesScreen = playerGui:FindFirstChild("Codes", true) 
                     or playerGui:FindFirstChild("Code", true)
                     or playerGui:FindFirstChild("Redeem", true)
    
    if not codesScreen then return nil end
    
    local textBox = codesScreen:FindFirstChild("Code Here", true) 
                 or codesScreen:FindFirstChildWhichIsA("TextBox")
    
    local submitBtn = codesScreen:FindFirstChild("Submit", true) 
                   or codesScreen:FindFirstChildWhichIsA("TextButton")
    
    if textBox and submitBtn then
        return textBox, submitBtn, codesScreen
    end
    return nil
end

-- Основная функция ввода и отправки кода
local function redeemCode(code)
    if not code or code:len() < 3 then return end
    
    local textBox, submitBtn = findCodesGui()
    
    if not textBox then
        -- Открываем меню кодов, если оно закрыто
        print("Открываем меню кодов...")
        -- Можно добавить симуляцию нажатия на кнопку Codes в главном меню, если нужно
        wait(0.5)
        textBox, submitBtn = findCodesGui()
    end
    
    if textBox and submitBtn then
        textBox.Text = code
        wait(0.2)
        
        if AUTO_SUBMIT and submitBtn then
            -- Симуляция нажатия
            submitBtn:Fire("MouseButton1Click")
            firesignal(submitBtn.Activated)
            print("✅ Код отправлен: " .. code)
        end
    else
        warn("Не удалось найти окно кодов")
    end
end

-- Отслеживание чата
Players.PlayerChatted:Connect(function(player, message)
    if player.Name:find(DEVELOPER_NAME) or player.Name:lower():find("sammy") then
        print("Сообщение от разработчика: " .. message)
        
        -- Ищем коды в сообщении (обычно это короткие слова в верхнем регистре)
        for word in message:gmatch("[%w_]+") do
            if word:len() >= 4 and (word:upper() == word or word:match("^[%w]+$")) then
                print("Найден возможный код: " .. word)
                task.spawn(function()
                    redeemCode(word)
                end)
            end
        end
    end
end)

-- Дополнительно: отслеживание через TextChatService (новый чат)
local success, TextChatService = pcall(function()
    return game:GetService("TextChatService")
end)

if success and TextChatService then
    TextChatService.MessageReceived:Connect(function(textChatMessage)
        local sender = textChatMessage.TextSource
        if sender then
            local player = Players:GetPlayerByUserId(sender.UserId)
            if player and (player.Name:find(DEVELOPER_NAME) or player.Name:lower():find("sammy")) then
                local msg = textChatMessage.Text
                for word in msg:gmatch("[%w_]+") do
                    if word:len() >= 4 then
                        task.spawn(redeemCode, word)
                    end
                end
            end
        end
    end)
end

print("✅ Скрипт работает! Ждём коды от Sammy.")
