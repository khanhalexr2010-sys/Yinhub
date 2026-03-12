-- Khởi tạo Rayfield UI
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "🔥 YIN ULTIMATE HUB 🔥",
    LoadingTitle = "Đang tải hệ thống...",
    LoadingSubtitle = "Bản quyền thuộc về Yin",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "YinHub_Data",
        FileName = "SaveConfig"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvitelink",
        RememberJoins = true
    },
    KeySystem = false -- Tắt hệ thống Key để vào thẳng
})

--------------------------------------------------
-- CÁC BIẾN TOÀN CỤC (GLOBAL VARIABLES)
--------------------------------------------------
_G.YinConfig = {
    SansDodge = false,
    AutoCash = false,
    AutoGuns = false,
    ESP_Players = false,
    ESP_Items = false,
    WalkSpeed = 16,
    TeleSpeed = 80
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

player.CharacterAdded:Connect(function(c)
    char, root, hum = c, c:WaitForChild("HumanoidRootPart"), c:WaitForChild("Humanoid")
end)

--------------------------------------------------
-- TAB 1: AUTO FARM (Gang Simulator)
--------------------------------------------------
local FarmTab = Window:CreateTab("💰 Auto Farm", 4483345998) -- Icon ID

FarmTab:CreateSection("Tính năng tự động nhặt")

FarmTab:CreateToggle({
    Name = "Tự động nhặt Tiền (Né Két/Void)",
    CurrentValue = false,
    Flag = "AutoCashToggle",
    Callback = function(Value)
        _G.YinConfig.AutoCash = Value
    end,
})

FarmTab:CreateToggle({
    Name = "Tự động nhặt Súng & Dao",
    CurrentValue = false,
    Flag = "AutoGunsToggle",
    Callback = function(Value)
        _G.YinConfig.AutoGuns = Value
    end,
})

FarmTab:CreateSlider({
    Name = "Tốc độ lướt (Tele Speed)",
    Range = {30, 200},
    Increment = 10,
    Suffix = "Studs/s",
    CurrentValue = 80,
    Flag = "TeleSpeedSlider",
    Callback = function(Value)
        _G.YinConfig.TeleSpeed = Value
    end,
})

--------------------------------------------------
-- TAB 2: COMBAT & SANS MODE
--------------------------------------------------
local CombatTab = Window:CreateTab("⚔️ Combat", 4483345998)

CombatTab:CreateSection("Kỹ năng sinh tồn")

CombatTab:CreateToggle({
    Name = "Bật Chế Độ Sans (Tự Động Né)",
    CurrentValue = false,
    Flag = "SansToggle",
    Callback = function(Value)
        _G.YinConfig.SansDodge = Value
    end,
})

CombatTab:CreateSlider({
    Name = "Tốc Độ Chạy (WalkSpeed)",
    Range = {16, 200},
    Increment = 2,
    Suffix = "Speed",
    CurrentValue = 16,
    Flag = "WalkSpeedSlider",
    Callback = function(Value)
        _G.YinConfig.WalkSpeed = Value
        if hum then hum.WalkSpeed = Value end
    end,
})

--------------------------------------------------
-- TAB 3: VISUALS (ESP XUYÊN TƯỜNG)
--------------------------------------------------
local ESPTab = Window:CreateTab("👁️ ESP Xuyên Tường", 4483345998)

ESPTab:CreateToggle({
    Name = "ESP Nhìn Thấy Người Chơi",
    CurrentValue = false,
    Flag = "ESPPlayerToggle",
    Callback = function(Value)
        _G.YinConfig.ESP_Players = Value
    end,
})

ESPTab:CreateToggle({
    Name = "ESP Quét Vật Phẩm (Màu Xanh)",
    CurrentValue = false,
    Flag = "ESPItemToggle",
    Callback = function(Value)
        _G.YinConfig.ESP_Items = Value
    end,
})

--------------------------------------------------
-- TAB 4: CÀI ĐẶT (SETTINGS)
--------------------------------------------------
local SettingsTab = Window:CreateTab("⚙️ Cài Đặt", 4483345998)

SettingsTab:CreateButton({
    Name = "❌ XÓA MENU (Destroy UI)",
    Callback = function()
        -- Tắt mọi chức năng trước khi xóa
        _G.YinConfig.AutoCash = false
        _G.YinConfig.AutoGuns = false
        _G.YinConfig.SansDodge = false
        _G.YinConfig.ESP_Items = false
        _G.YinConfig.ESP_Players = false
        if hum then hum.WalkSpeed = 16 end
        
        -- Dọn dẹp ESP Visuals
        for _, v in pairs(workspace:GetDescendants()) do
            if v.Name == "YinVisual" then v:Destroy() end
        end
        
        -- Phá hủy Rayfield UI
        Rayfield:Destroy()
    end,
})

--------------------------------------------------
-- HỆ THỐNG LOGIC CHẠY NGẦM BÊN DƯỚI
--------------------------------------------------

-- 1. Tốc độ & Sans Dodge
RunService.RenderStepped:Connect(function()
    if not root or not hum then return end
    
    -- Giữ WalkSpeed
    if _G.YinConfig.WalkSpeed > 16 then hum.WalkSpeed = _G.YinConfig.WalkSpeed end
    
    -- Sans Dodge (Né quái/hitbox)
    if _G.YinConfig.SansDodge then
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Parent ~= char and (v.Name:lower():find("hitbox") or v.Name:lower():find("danger")) then
                if (v.Position - root.Position).Magnitude < 15 then
                    root.CFrame = root.CFrame * CFrame.new(0, 0, 15) -- Dịch chuyển lùi
                end
            end
        end
    end
end)

-- 2. Vòng Lặp Auto Farm & ESP
task.spawn(function()
    while task.wait(0.5) do
        for _, v in pairs(workspace:GetDescendants()) do
            -- LOGIC ESP ITEMS
            local isItem = v:IsA("ProximityPrompt") or v:IsA("Tool") or v.Name:lower():find("cash")
            
            if isItem and _G.YinConfig.ESP_Items then
                local p = (v:IsA("BasePart") and v) or v.Parent
                if p and p:IsA("BasePart") and not p:FindFirstChild("YinVisual") then
                    local s = Instance.new("SelectionSphere", p)
                    s.Name = "YinVisual"
                    s.Color3 = Color3.new(0, 1, 0)
                end
            elseif not _G.YinConfig.ESP_Items then
                local p = (v:IsA("BasePart") and v) or v.Parent
                if p and p:FindFirstChild("YinVisual") then p.YinVisual:Destroy() end
            end
            
            -- LOGIC AUTO FARM (Gang Simulator)
            if (_G.YinConfig.AutoCash or _G.YinConfig.AutoGuns) and isItem then
                local p = (v:IsA("BasePart") and v) or v.Parent
                
                -- Lọc: Không lấy đồ dưới Void (Y < -30) và Không lấy đồ trong Két (Safe)
                if p and p:IsA("BasePart") and p.Position.Y > -30 and not p:FindFirstAncestor("Safe") and not p:FindFirstAncestor("Két") then
                    
                    local shouldGo = false
                    if _G.YinConfig.AutoCash and (v.Name:lower():find("cash") or v.Name:lower():find("money")) then
                        shouldGo = true
                    elseif _G.YinConfig.AutoGuns and (v:IsA("Tool") or v.Name:lower():find("gun") or v.Name:lower():find("knife")) then
                        -- Không lấy súng trên tay người khác
                        if not v:FindFirstAncestorWhichIsA("Model"):FindFirstChild("Humanoid") then
                            shouldGo = true
                        end
                    end
                    
                    if shouldGo then
                        local dist = (root.Position - p.Position).Magnitude
                        local tween = TweenService:Create(root, TweenInfo.new(dist / _G.YinConfig.TeleSpeed, Enum.EasingStyle.Linear), {CFrame = CFrame.new(p.Position + Vector3.new(0, 2, 0))})
                        tween:Play()
                        tween.Completed:Wait()
                        task.wait(0.2)
                    end
                end
            end
        end
    end
end)
