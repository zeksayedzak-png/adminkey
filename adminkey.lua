-- ============================================
-- 🔐 VERIFICATION KEYS EXTRACTOR v8.0
-- ⚡ يستخرج مفاتيح التحقق من الـ Server
-- 📱 للهاتف: loadstring(game:HttpGet(""))()
-- ============================================

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

print("🔐 Verification Keys Extractor Loading...")

-- 🔧 نظام استخراج المفاتيح
local KEY_EXTRACTOR = {
    active = true,
    
    -- أنواع مفاتيح التحقق
    verificationPatterns = {
        "verify", "validation", "check", "auth", "authenticate",
        "key", "token", "secret", "signature", "hash",
        "password", "code", "pin", "pass", "credential",
        "access", "permission", "license", "cert", "certificate",
        "valid", "authorize", "confirm", "approve"
    },
    
    -- النتائج
    results = {
        remoteKeys = {},    -- مفاتيح في Remotes
        moduleKeys = {},    -- مفاتيح في Modules
        valueKeys = {},     -- مفاتيح في Values
        attributeKeys = {}, -- مفاتيح في Attributes
        scriptKeys = {},    -- مفاتيح في Scripts
        total = 0
    }
}

-- ⚡ 1. البحث عن مفاتيح في RemoteEvents/Functions
local function EXTRACT_REMOTE_KEYS()
    print("🔍 البحث في Remotes...")
    
    local found = 0
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    
    for _, remote in pairs(ReplicatedStorage:GetDescendants()) do
        if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then
            local remoteName = remote.Name:lower()
            
            -- تحقق إذا كان الريموت لتحقق
            for _, pattern in pairs(KEY_EXTRACTOR.verificationPatterns) do
                if remoteName:find(pattern) then
                    table.insert(KEY_EXTRACTOR.results.remoteKeys, {
                        name = remote.Name,
                        type = remote.ClassName,
                        path = remote:GetFullName(),
                        keyType = "Remote Verification",
                        pattern = pattern
                    })
                    found = found + 1
                    break
                end
            end
            
            -- البحث في الأطفال (لو فيه قيم)
            for _, child in pairs(remote:GetDescendants()) do
                if child:IsA("StringValue") or child:IsA("NumberValue") then
                    local childName = child.Name:lower()
                    for _, pattern in pairs(KEY_EXTRACTOR.verificationPatterns) do
                        if childName:find(pattern) then
                            table.insert(KEY_EXTRACTOR.results.remoteKeys, {
                                name = child.Name,
                                value = child.Value,
                                parent = remote.Name,
                                path = child:GetFullName(),
                                keyType = "Remote Child Key",
                                pattern = pattern
                            })
                            found = found + 1
                        end
                    end
                end
            end
        end
    end
    
    KEY_EXTRACTOR.results.total = KEY_EXTRACTOR.results.total + found
    return found
end

-- ⚡ 2. البحث في ModuleScripts (أغلب المفاتيح هنا)
local function EXTRACT_MODULE_KEYS()
    print("🔍 البحث في Modules...")
    
    local found = 0
    
    for _, module in pairs(game:GetDescendants()) do
        if module:IsA("ModuleScript") then
            pcall(function()
                local source = module.Source
                if source and #source > 0 then
                    local lowerSource = source:lower()
                    
                    for _, pattern in pairs(KEY_EXTRACTOR.verificationPatterns) do
                        if lowerSource:find(pattern) then
                            -- استخراج السطر اللي فيه المفتاح
                            local lines = {}
                            for line in source:gmatch("[^\n]+") do
                                if line:lower():find(pattern) then
                                    table.insert(lines, line:gsub("%s+", " "):sub(1, 150))
                                end
                            end
                            
                            if #lines > 0 then
                                table.insert(KEY_EXTRACTOR.results.moduleKeys, {
                                    name = module.Name,
                                    path = module:GetFullName(),
                                    keyType = "Module Key",
                                    pattern = pattern,
                                    lines = lines,
                                    lineCount = #lines
                                })
                                found = found + 1
                                break
                            end
                        end
                    end
                end
            end)
        end
    end
    
    KEY_EXTRACTOR.results.total = KEY_EXTRACTOR.results.total + found
    return found
end

-- ⚡ 3. البحث في Values (StringValue, IntValue, etc.)
local function EXTRACT_VALUE_KEYS()
    print("🔍 البحث في Values...")
    
    local found = 0
    
    for _, value in pairs(game:GetDescendants()) do
        if value:IsA("StringValue") or value:IsA("IntValue") or value:IsA("NumberValue") then
            local valueName = value.Name:lower()
            
            -- تحقق من الاسم
            for _, pattern in pairs(KEY_EXTRACTOR.verificationPatterns) do
                if valueName:find(pattern) then
                    table.insert(KEY_EXTRACTOR.results.valueKeys, {
                        name = value.Name,
                        value = value.Value,
                        type = value.ClassName,
                        path = value:GetFullName(),
                        keyType = "Verification Value",
                        pattern = pattern
                    })
                    found = found + 1
                    break
                end
            end
            
            -- تحقق من القيمة إذا كانت تشبه مفتاح
            local strValue = tostring(value.Value)
            if #strValue >= 8 then
                -- هل تشبه GUID/Token؟
                if strValue:match("^[%w%-%_]+$") and 
                   strValue:match("%d") and 
                   strValue:match("%a") then
                    table.insert(KEY_EXTRACTOR.results.valueKeys, {
                        name = value.Name,
                        value = strValue,
                        type = "Possible Key",
                        path = value:GetFullName(),
                        keyType = "Possible Token",
                        pattern = "auto-detected"
                    })
                    found = found + 1
                end
            end
        end
    end
    
    KEY_EXTRACTOR.results.total = KEY_EXTRACTOR.results.total + found
    return found
end

-- ⚡ 4. البحث في Attributes
local function EXTRACT_ATTRIBUTE_KEYS()
    print("🔍 البحث في Attributes...")
    
    local found = 0
    
    for _, obj in pairs(game:GetDescendants()) do
        for _, attrName in pairs(obj:GetAttributes()) do
            local attrNameLower = attrName:lower()
            local attrValue = tostring(obj:GetAttribute(attrName))
            
            -- تحقق من اسم الـ Attribute
            for _, pattern in pairs(KEY_EXTRACTOR.verificationPatterns) do
                if attrNameLower:find(pattern) then
                    table.insert(KEY_EXTRACTOR.results.attributeKeys, {
                        object = obj.Name,
                        className = obj.ClassName,
                        attribute = attrName,
                        value = attrValue,
                        path = obj:GetFullName(),
                        keyType = "Attribute Key",
                        pattern = pattern
                    })
                    found = found + 1
                    break
                end
            end
            
            -- تحقق من القيمة إذا كانت تشبه مفتاح
            if #attrValue >= 8 then
                if attrValue:match("^[%w]+$") and 
                   attrValue:match("%d") and 
                   attrValue:match("%a") then
                    table.insert(KEY_EXTRACTOR.results.attributeKeys, {
                        object = obj.Name,
                        className = obj.ClassName,
                        attribute = attrName,
                        value = attrValue,
                        path = obj:GetFullName(),
                        keyType = "Possible Attribute Key",
                        pattern = "auto-detected"
                    })
                    found = found + 1
                end
            end
        end
    end
    
    KEY_EXTRACTOR.results.total = KEY_EXTRACTOR.results.total + found
    return found
end

-- ⚡ 5. البحث في Scripts عن كود التحقق
local function EXTRACT_SCRIPT_KEYS()
    print("🔍 البحث في Scripts...")
    
    local found = 0
    
    for _, script in pairs(game:GetDescendants()) do
        if script:IsA("Script") or script:IsA("LocalScript") then
            pcall(function()
                local source = script.Source
                if source and #source > 0 then
                    -- البحث عن أنماط التحقق
                    local verificationCode = {}
                    
                    -- أنماط شائعة للتحقق
                    local checkPatterns = {
                        "if.*verify", "if.*check", "if.*valid",
                        "validate%(", "verify%(", "check%(",
                        "==.*key", "==.*token", "==.*secret",
                        "password.*==", "code.*==", "pin.*=="
                    }
                    
                    for _, pattern in ipairs(checkPatterns) do
                        if source:find(pattern) then
                            -- استخراج السطر
                            for line in source:gmatch("[^\n]+") do
                                if line:find(pattern) then
                                    table.insert(verificationCode, {
                                        line = line:gsub("%s+", " "):sub(1, 100),
                                        pattern = pattern
                                    })
                                end
                            end
                        end
                    end
                    
                    if #verificationCode > 0 then
                        table.insert(KEY_EXTRACTOR.results.scriptKeys, {
                            name = script.Name,
                            type = script.ClassName,
                            path = script:GetFullName(),
                            keyType = "Verification Code",
                            codeSnippets = verificationCode,
                            snippetCount = #verificationCode
                        })
                        found = found + 1
                    end
                end
            end)
        end
    end
    
    KEY_EXTRACTOR.results.total = KEY_EXTRACTOR.results.total + found
    return found
end

-- ⚡ 6. المسح الشامل
local function DEEP_SCAN_ALL()
    print("🔐 بدء المسح الشامل للمفاتيح...")
    
    KEY_EXTRACTOR.results = {
        remoteKeys = {}, moduleKeys = {}, valueKeys = {},
        attributeKeys = {}, scriptKeys = {}, total = 0
    }
    
    local results = {
        remotes = EXTRACT_REMOTE_KEYS(),
        modules = EXTRACT_MODULE_KEYS(),
        values = EXTRACT_VALUE_KEYS(),
        attributes = EXTRACT_ATTRIBUTE_KEYS(),
        scripts = EXTRACT_SCRIPT_KEYS()
    }
    
    print("\n" .. string.rep("📊", 40))
    print("📊 نتائج استخراج مفاتيح التحقق:")
    print("🔗 Remotes: " .. results.remotes)
    print("📦 Modules: " .. results.modules)
    print("💾 Values: " .. results.values)
    print("🏷️ Attributes: " .. results.attributes)
    print("📜 Scripts: " .. results.scripts)
    print("🔑 الإجمالي: " .. KEY_EXTRACTOR.results.total)
    print(string.rep("📊", 40))
    
    return KEY_EXTRACTOR.results
end

-- ⚡ 7. إنشاء نص للنسخ
local function CREATE_KEYS_TEXT()
    if KEY_EXTRACTOR.results.total == 0 then
        return "❌ لم يتم العثور على مفاتيح تحقق!\n\n🔐 اضغط SCAN للبحث"
    end
    
    local text = ""
    text = text .. "🔐 ====== VERIFICATION KEYS REPORT ======\n\n"
    text = text .. "📅 " .. os.date("%Y-%m-%d %H:%M:%S") .. "\n"
    text = text .. "🔑 إجمالي المفاتيح: " .. KEY_EXTRACTOR.results.total .. "\n\n"
    
    local keyIndex = 1
    
    -- Remote Keys
    if #KEY_EXTRACTOR.results.remoteKeys > 0 then
        text = text .. "🔗 REMOTE VERIFICATION KEYS (" .. #KEY_EXTRACTOR.results.remoteKeys .. "):\n"
        for _, key in ipairs(KEY_EXTRACTOR.results.remoteKeys) do
            text = text .. keyIndex .. ". [" .. key.keyType .. "]\n"
            text = text .. "   📝 الاسم: " .. key.name .. "\n"
            text = text .. "   📁 النوع: " .. (key.type or "N/A") .. "\n"
            if key.value then
                text = text .. "   🔑 القيمة: " .. key.value .. "\n"
            end
            text = text .. "   🎯 النمط: " .. key.pattern .. "\n"
            text = text .. "   📍 المسار: " .. key.path .. "\n\n"
            keyIndex = keyIndex + 1
        end
    end
    
    -- Module Keys
    if #KEY_EXTRACTOR.results.moduleKeys > 0 then
        text = text .. "📦 MODULE VERIFICATION KEYS (" .. #KEY_EXTRACTOR.results.moduleKeys .. "):\n"
        for _, key in ipairs(KEY_EXTRACTOR.results.moduleKeys) do
            text = text .. keyIndex .. ". [" .. key.keyType .. "]\n"
            text = text .. "   📝 الاسم: " .. key.name .. "\n"
            text = text .. "   🎯 النمط: " .. key.pattern .. "\n"
            text = text .. "   📍 المسار: " .. key.path .. "\n"
            if key.lines and #key.lines > 0 then
                text = text .. "   📜 الكود:\n"
                for i, line in ipairs(key.lines) do
                    text = text .. "      " .. i .. ". " .. line .. "\n"
                end
            end
            text = text .. "\n"
            keyIndex = keyIndex + 1
        end
    end
    
    -- Value Keys
    if #KEY_EXTRACTOR.results.valueKeys > 0 then
        text = text .. "💾 VALUE VERIFICATION KEYS (" .. #KEY_EXTRACTOR.results.valueKeys .. "):\n"
        for _, key in ipairs(KEY_EXTRACTOR.results.valueKeys) do
            text = text .. keyIndex .. ". [" .. key.keyType .. "]\n"
            text = text .. "   📝 الاسم: " .. key.name .. "\n"
            text = text .. "   📁 النوع: " .. key.type .. "\n"
            text = text .. "   🔑 القيمة: " .. key.value .. "\n"
            text = text .. "   🎯 النمط: " .. key.pattern .. "\n"
            text = text .. "   📍 المسار: " .. key.path .. "\n\n"
            keyIndex = keyIndex + 1
        end
    end
    
    -- Attribute Keys
    if #KEY_EXTRACTOR.results.attributeKeys > 0 then
        text = text .. "🏷️ ATTRIBUTE VERIFICATION KEYS (" .. #KEY_EXTRACTOR.results.attributeKeys .. "):\n"
        for _, key in ipairs(KEY_EXTRACTOR.results.attributeKeys) do
            text = text .. keyIndex .. ". [" .. key.keyType .. "]\n"
            text = text .. "   🎯 الكائن: " .. key.object .. "\n"
            text = text .. "   📁 النوع: " .. key.className .. "\n"
            text = text .. "   🏷️ الـ Attribute: " .. key.attribute .. "\n"
            text = text .. "   🔑 القيمة: " .. key.value .. "\n"
            text = text .. "   📍 المسار: " .. key.path .. "\n\n"
            keyIndex = keyIndex + 1
        end
    end
    
    text = text .. "🔐 ====== END OF REPORT ======\n"
    text = text .. "🔍 Generated by Verification Keys Extractor\n"
    
    return text
end

-- 🎨 واجهة الهاتف
local function CREATE_KEYS_UI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "KeysExtractorUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- الإطار
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.9, 0, 0.7, 0)
    frame.Position = UDim2.new(0.05, 0, 0.15, 0)
    frame.BackgroundColor3 = Color3.fromRGB(20, 40, 60)
    frame.BackgroundTransparency = 0.1
    frame.BorderSizePixel = 2
    frame.BorderColor3 = Color3.fromRGB(0, 200, 255)
    frame.Active = true
    frame.Draggable = true
    frame.Parent = screenGui
    
    -- العنوان
    local title = Instance.new("TextLabel")
    title.Text = "🔐 VERIFICATION KEYS EXTRACTOR"
    title.Size = UDim2.new(1, 0, 0.1, 0)
    title.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 16
    title.Parent = frame
    
    -- زر المسح
    local scanBtn = Instance.new("TextButton")
    scanBtn.Text = "🔍 SCAN VERIFICATION KEYS"
    scanBtn.Size = UDim2.new(0.9, 0, 0.12, 0)
    scanBtn.Position = UDim2.new(0.05, 0, 0.12, 0)
    scanBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
    scanBtn.TextColor3 = Color3.new(1, 1, 1)
    scanBtn.Font = Enum.Font.GothamBlack
    scanBtn.TextSize = 14
    scanBtn.Parent = frame
    
    -- منطقة النتائج
    local resultsFrame = Instance.new("ScrollingFrame")
    resultsFrame.Size = UDim2.new(0.9, 0, 0.5, 0)
    resultsFrame.Position = UDim2.new(0.05, 0, 0.26, 0)
    resultsFrame.BackgroundColor3 = Color3.fromRGB(30, 50, 70)
    resultsFrame.BorderSizePixel = 0
    resultsFrame.ScrollBarThickness = 8
    resultsFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    resultsFrame.Parent = frame
    
    -- زر النسخ
    local copyBtn = Instance.new("TextButton")
    copyBtn.Text = "📋 نسخ كل المفاتيح"
    copyBtn.Size = UDim2.new(0.9, 0, 0.08, 0)
    copyBtn.Position = UDim2.new(0.05, 0, 0.78, 0)
    copyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    copyBtn.TextColor3 = Color3.new(1, 1, 1)
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextSize = 14
    copyBtn.Parent = frame
    
    -- حقل النسخ
    local copyBox = Instance.new("TextBox")
    copyBox.Size = UDim2.new(0.8, 0, 0.4, 0)
    copyBox.Position = UDim2.new(0.1, 0, 0.3, 0)
    copyBox.BackgroundColor3 = Color3.fromRGB(40, 60, 80)
    copyBox.TextColor3 = Color3.new(1, 1, 1)
    copyBox.Text = "📋 النتائج ستظهر هنا..."
    copyBox.TextWrapped = true
    copyBox.MultiLine = true
    copyBox.Visible = false
    copyBox.Parent = frame
    
    -- عرض النتائج في الـ ScrollingFrame
    local function displayKeys()
        resultsFrame:ClearAllChildren()
        
        local yOffset = 5
        local keyIndex = 1
        
        local function addKeyDisplay(keyData, category)
            local keyFrame = Instance.new("Frame")
            keyFrame.Size = UDim2.new(0.96, 0, 0, 70)
            keyFrame.Position = UDim2.new(0.02, 0, 0, yOffset)
            keyFrame.BackgroundColor3 = Color3.fromRGB(40, 60, 80)
            keyFrame.BorderSizePixel = 0
            
            -- رقم المفتاح
            local numLabel = Instance.new("TextLabel")
            numLabel.Text = keyIndex .. ". [" .. category .. "]"
            numLabel.Size = UDim2.new(0.95, 0, 0.25, 0)
            numLabel.Position = UDim2.new(0.02, 0, 0.05, 0)
            numLabel.BackgroundTransparency = 1
            numLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
            numLabel.Font = Enum.Font.GothamBold
            numLabel.TextSize = 10
            numLabel.TextXAlignment = Enum.TextXAlignment.Left
            numLabel.Parent = keyFrame
            
            -- الاسم
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Text = keyData.name or keyData.object or "Unknown"
            nameLabel.Size = UDim2.new(0.95, 0, 0.25, 0)
            nameLabel.Position = UDim2.new(0.02, 0, 0.3, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.TextColor3 = Color3.new(1, 1, 1)
            nameLabel.Font = Enum.Font.Gotham
            nameLabel.TextSize = 11
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
            nameLabel.Parent = keyFrame
            
            -- القيمة (إذا موجودة)
            if keyData.value or keyData.pattern then
                local valueLabel = Instance.new("TextLabel")
                valueLabel.Text = "🔑 " .. (keyData.value or keyData.pattern or "Code Pattern")
                valueLabel.Size = UDim2.new(0.95, 0, 0.25, 0)
                valueLabel.Position = UDim2.new(0.02, 0, 0.55, 0)
                valueLabel.BackgroundTransparency = 1
                valueLabel.TextColor3 = Color3.fromRGB(200, 255, 200)
                valueLabel.Font = Enum.Font.Gotham
                valueLabel.TextSize = 9
                valueLabel.TextXAlignment = Enum.TextXAlignment.Left
                valueLabel.TextTruncate = Enum.TextTruncate.AtEnd
                valueLabel.Parent = keyFrame
            end
            
            -- زر نسخ
            local copyKeyBtn = Instance.new("TextButton")
            copyKeyBtn.Text = "📋"
            copyKeyBtn.Size = UDim2.new(0.1, 0, 0.6, 0)
            copyKeyBtn.Position = UDim2.new(0.88, 0, 0.2, 0)
            copyKeyBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
            copyKeyBtn.Font = Enum.Font.GothamBold
            copyKeyBtn.TextSize = 12
            copyKeyBtn.Parent = keyFrame
            
            copyKeyBtn.MouseButton1Click:Connect(function()
                local copyText = "🔐 Verification Key #" .. keyIndex .. "\n"
                copyText = copyText .. "📁 Category: " .. category .. "\n"
                copyText = copyText .. "📝 Name: " .. (keyData.name or keyData.object or "Unknown") .. "\n"
                if keyData.value then
                    copyText = copyText .. "🔑 Value: " .. keyData.value .. "\n"
                end
                if keyData.pattern then
                    copyText = copyText .. "🎯 Pattern: " .. keyData.pattern .. "\n"
                end
                copyText = copyText .. "📍 Path: " .. (keyData.path or "Unknown")
                
                pcall(function()
                    setclipboard(copyText)
                    copyKeyBtn.Text = "✅"
                    task.wait(1)
                    copyKeyBtn.Text = "📋"
                end)
            end)
            
            keyFrame.Parent = resultsFrame
            yOffset = yOffset + 75
            keyIndex = keyIndex + 1
        end
        
        -- عرض كل المفاتيح
        for _, key in ipairs(KEY_EXTRACTOR.results.remoteKeys) do
            addKeyDisplay(key, "Remote")
        end
        
        for _, key in ipairs(KEY_EXTRACTOR.results.valueKeys) do
            addKeyDisplay(key, "Value")
        end
        
        for _, key in ipairs(KEY_EXTRACTOR.results.attributeKeys) do
            addKeyDisplay(key, "Attribute")
        end
        
        resultsFrame.CanvasSize = UDim2.new(0, 0, 0, yOffset)
    end
    
    -- حدث المسح
    scanBtn.MouseButton1Click:Connect(function()
        scanBtn.Text = "🔍 جاري البحث عن المفاتيح..."
        scanBtn.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
        
        task.spawn(function()
            local results = DEEP_SCAN_ALL()
            
            scanBtn.Text = "✅ تم العثور على " .. results.total .. " مفتاح"
            scanBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            
            -- عرض النتائج
            displayKeys()
            
            task.wait(2)
            scanBtn.Text = "🔍 SCAN VERIFICATION KEYS"
            scanBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
        end)
    end)
    
    -- حدث النسخ
    copyBtn.MouseButton1Click:Connect(function()
        local keysText = CREATE_KEYS_TEXT()
        
        copyBtn.Text = "📋 جاري النسخ..."
        
        task.spawn(function()
            pcall(function()
                setclipboard(keysText)
                copyBtn.Text = "✅ تم النسخ!"
                
                -- عرض للنسخ اليدوي
                copyBox.Text = keysText
                copyBox.Visible = true
                
                task.wait(3)
                copyBox.Visible = false
            end)
            
            task.wait(1)
            copyBtn.Text = "📋 نسخ كل المفاتيح"
        end)
    end)
    
    return screenGui
end

-- 🚀 التشغيل
task.spawn(function()
    wait(2)
    
    print("\n" .. string.rep("🔐", 50))
    print("🔐 VERIFICATION KEYS EXTRACTOR v8.0")
    print("⚡ يستخرج مفاتيح التحقق من السيرفر")
    print("📱 مصمم للهاتف")
    print(string.rep("🔐", 50))
    
    CREATE_KEYS_UI()
    
    print("\n" .. string.rep("✅", 40))
    print("✅ النظام جاهز!")
    print("🔍 اضغط SCAN للبحث عن مفاتيح التحقق")
    print("📋 اضغط 'نسخ كل المفاتيح' للنسخ")
    print("📱 اسحب الواجهة لتحريكها")
    print(string.rep("✅", 40))
end)

print("\n✅ Verification Keys Extractor Loaded!")
print("📱 Mobile: loadstring(game:HttpGet(''))()")
print("🔐 Extracts: Verification keys, tokens, secrets")
