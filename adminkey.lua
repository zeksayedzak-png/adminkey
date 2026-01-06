-- ============================================
-- 🔑 DEEP KEY SCANNER ULTIMATE v10.0
-- ⚡ يستخرج كل المفاتيح من قلب الماب
-- 📱 للهاتف: loadstring(game:HttpGet(""))()
-- ============================================

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local HttpService = game:GetService("HttpService")

print("🔍 Deep Key Scanner Loading...")

-- 🔧 نظام المسح المتعمق
local DEEP_SCANNER = {
    active = true,
    scanning = false,
    
    -- أنواع المفاتيح للبحث عنها
    keyPatterns = {
        "key", "token", "secret", "password", "api", 
        "auth", "access", "id", "code", "license",
        "credential", "signature", "hash", "salt"
    },
    
    -- نتائج المسح
    results = {
        items = {},
        tools = {},
        scripts = {},
        modules = {},
        remotes = {},
        values = {},
        strings = {},
        total = 0
    }
}

-- ⚡ 1. البحث المتعمق عن المفاتيح
local function DEEP_SCAN_NOW()
    print("🔍 بدء المسح المتعمق...")
    
    DEEP_SCANNER.scanning = true
    DEEP_SCANNER.results = {
        items = {}, tools = {}, scripts = {}, 
        modules = {}, remotes = {}, values = {},
        strings = {}, total = 0
    }
    
    local startTime = tick()
    local scannedObjects = 0
    
    -- البحث في كل أماكن اللعبة
    local searchLocations = {
        game:GetService("Workspace"),
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerScriptService"),
        game:GetService("ServerStorage"),
        game:GetService("Lighting"),
        game:GetService("Players"),
        game:GetService("StarterPlayer"),
        game:GetService("StarterGui")
    }
    
    for _, location in pairs(searchLocations) do
        pcall(function()
            for _, obj in pairs(location:GetDescendants()) do
                scannedObjects = scannedObjects + 1
                
                -- 1. البحث في Items (أدوات)
                if obj:IsA("Tool") then
                    scanTool(obj)
                end
                
                -- 2. البحث في ModuleScripts
                if obj:IsA("ModuleScript") then
                    scanModule(obj)
                end
                
                -- 3. البحث في Scripts
                if obj:IsA("Script") or obj:IsA("LocalScript") then
                    scanScript(obj)
                end
                
                -- 4. البحث في Values
                if obj:IsA("StringValue") or obj:IsA("IntValue") or obj:IsA("NumberValue") then
                    scanValue(obj)
                end
                
                -- 5. البحث في Attributes
                scanAttributes(obj)
            end
        end)
    end
    
    -- البحث في الـ PlayerGui الخاص باللاعب
    pcall(function()
        for _, obj in pairs(playerGui:GetDescendants()) do
            scannedObjects = scannedObjects + 1
            scanObject(obj)
        end
    end)
    
    local scanTime = tick() - startTime
    
    print("\n" .. string.rep("📊", 40))
    print("📊 نتائج المسح المتعمق:")
    print("⏱️ الوقت: " .. string.format("%.2f", scanTime) .. " ثانية")
    print("🔍 الكائنات المفحوصة: " .. scannedObjects)
    print("🔑 المفاتيح الموجودة: " .. DEEP_SCANNER.results.total)
    print("📦 Items: " .. #DEEP_SCANNER.results.items)
    print("🛠️ Tools: " .. #DEEP_SCANNER.results.tools)
    print("📜 Scripts: " .. #DEEP_SCANNER.results.scripts)
    print("📦 Modules: " .. #DEEP_SCANNER.results.modules)
    print("🔗 Remotes: " .. #DEEP_SCANNER.results.remotes)
    print("💾 Values: " .. #DEEP_SCANNER.results.values)
    print("📝 Strings: " .. #DEEP_SCANNER.results.strings)
    print(string.rep("📊", 40))
    
    DEEP_SCANNER.scanning = false
    return DEEP_SCANNER.results
end

-- 🔍 فحص Tool
local function scanTool(tool)
    local toolInfo = {
        name = tool.Name,
        path = tool:GetFullName(),
        className = tool.ClassName,
        keys = {}
    }
    
    -- البحث في Attributes
    for _, attrName in pairs(tool:GetAttributes()) do
        local attrValue = tool:GetAttribute(attrName)
        if isKeyLike(attrName, attrValue) then
            table.insert(toolInfo.keys, {
                type = "Attribute",
                name = attrName,
                value = tostring(attrValue),
                path = tool:GetFullName()
            })
        end
    end
    
    -- البحث في الأطفال
    for _, child in pairs(tool:GetDescendants()) do
        if child:IsA("StringValue") then
            if isKeyLike(child.Name, child.Value) then
                table.insert(toolInfo.keys, {
                    type = "StringValue",
                    name = child.Name,
                    value = child.Value,
                    path = child:GetFullName()
                })
            end
        end
    end
    
    if #toolInfo.keys > 0 then
        table.insert(DEEP_SCANNER.results.tools, toolInfo)
        DEEP_SCANNER.results.total = DEEP_SCANNER.results.total + #toolInfo.keys
    end
end

-- 🔍 فحص ModuleScript
local function scanModule(module)
    local moduleInfo = {
        name = module.Name,
        path = module:GetFullName(),
        keys = {}
    }
    
    pcall(function()
        local source = module.Source
        if source and #source > 0 then
            -- البحث عن مفاتيح في الكود
            for _, pattern in pairs(DEEP_SCANNER.keyPatterns) do
                local lowerSource = source:lower()
                local startPos = 1
                
                while true do
                    local pos = lowerSource:find(pattern, startPos, true)
                    if not pos then break end
                    
                    -- استخراج الكلمة الكاملة
                    local wordStart = math.max(1, pos - 30)
                    local wordEnd = math.min(#source, pos + 50)
                    local context = source:sub(wordStart, wordEnd)
                    
                    table.insert(moduleInfo.keys, {
                        type = "Source Code",
                        pattern = pattern,
                        context = context,
                        path = module:GetFullName()
                    })
                    
                    startPos = pos + 1
                end
            end
        end
    end)
    
    if #moduleInfo.keys > 0 then
        table.insert(DEEP_SCANNER.results.modules, moduleInfo)
        DEEP_SCANNER.results.total = DEEP_SCANNER.results.total + #moduleInfo.keys
    end
end

-- 🔍 فحص Script
local function scanScript(script)
    local scriptInfo = {
        name = script.Name,
        path = script:GetFullName(),
        type = script.ClassName,
        keys = {}
    }
    
    pcall(function()
        local source = script.Source
        if source and #source > 0 then
            -- البحث عن قيم تشبه المفاتيح
            for line in source:gmatch("[^\n]+") do
                for _, pattern in pairs(DEEP_SCANNER.keyPatterns) do
                    if line:lower():find(pattern) then
                        -- تحقق إذا كان يحتوي على قيمة
                        if line:find("=") or line:find('"') or line:find("'") then
                            table.insert(scriptInfo.keys, {
                                type = "Code Line",
                                line = line:gsub("%s+", " "):sub(1, 100),
                                pattern = pattern,
                                path = script:GetFullName()
                            })
                        end
                    end
                end
            end
        end
    end)
    
    if #scriptInfo.keys > 0 then
        table.insert(DEEP_SCANNER.results.scripts, scriptInfo)
        DEEP_SCANNER.results.total = DEEP_SCANNER.results.total + #scriptInfo.keys
    end
end

-- 🔍 فحص Value
local function scanValue(value)
    local valueInfo = {
        name = value.Name,
        path = value:GetFullName(),
        type = value.ClassName,
        value = value.Value,
        keys = {}
    }
    
    if isKeyLike(value.Name, tostring(value.Value)) then
        table.insert(valueInfo.keys, {
            type = "Direct Value",
            value = tostring(value.Value),
            path = value:GetFullName()
        })
    end
    
    if #valueInfo.keys > 0 then
        table.insert(DEEP_SCANNER.results.values, valueInfo)
        DEEP_SCANNER.results.total = DEEP_SCANNER.results.total + #valueInfo.keys
    end
end

-- 🔍 فحص Attributes
local function scanAttributes(obj)
    for _, attrName in pairs(obj:GetAttributes()) do
        local attrValue = obj:GetAttribute(attrName)
        if isKeyLike(attrName, tostring(attrValue)) then
            table.insert(DEEP_SCANNER.results.strings, {
                type = "Attribute",
                name = attrName,
                value = tostring(attrValue),
                path = obj:GetFullName(),
                object = obj.Name
            })
            DEEP_SCANNER.results.total = DEEP_SCANNER.results.total + 1
        end
    end
end

-- 🔍 فحص كائن عام
local function scanObject(obj)
    -- التحقق من الاسم
    for _, pattern in pairs(DEEP_SCANNER.keyPatterns) do
        if obj.Name:lower():find(pattern) then
            table.insert(DEEP_SCANNER.results.strings, {
                type = "Object Name",
                name = obj.Name,
                path = obj:GetFullName(),
                className = obj.ClassName
            })
            DEEP_SCANNER.results.total = DEEP_SCANNER.results.total + 1
        end
    end
end

-- 🔍 دالة التحقق إذا كانت تشبه مفتاح
local function isKeyLike(name, value)
    if not value then return false end
    
    local strValue = tostring(value):lower()
    local strName = name:lower()
    
    -- تحقق من الاسم
    for _, pattern in pairs(DEEP_SCANNER.keyPatterns) do
        if strName:find(pattern) then
            return true
        end
    end
    
    -- تحقق من القيمة (إذا كانت تشبه مفتاح)
    if #strValue >= 8 then
        -- هل تحتوي على أرقام وحروف فقط؟
        if strValue:match("^[%w%-%_]+$") then
            -- هل فيها أرقام وحروف معاً؟
            if strValue:match("%d") and strValue:match("%a") then
                return true
            end
        end
        
        -- هل هي GUID/UUID؟
        if strValue:match("^{?[%x]+%-[%x]+%-[%x]+%-[%x]+%-[%x]+}?$") then
            return true
        end
        
        -- هل هي Base64؟
        if strValue:match("^[%w%+/]+=*$") and #strValue >= 20 then
            return true
        end
    end
    
    return false
end

-- ⚡ 2. إنشاء نص للنسخ
local function CREATE_RESULTS_TEXT()
    if DEEP_SCANNER.results.total == 0 then
        return "❌ لم يتم العثور على أي مفاتيح!\n\n🔍 اضغط SCAN NOW للمسح"
    end
    
    local text = ""
    text = text .. "🔑 ====== DEEP KEY SCAN RESULTS ======\n\n"
    text = text .. "📊 إجمالي المفاتيح: " .. DEEP_SCANNER.results.total .. "\n"
    text = text .. "⏰ " .. os.date("%Y-%m-%d %H:%M:%S") .. "\n\n"
    
    -- إضافة كل النتائج
    local keyIndex = 1
    
    -- Tools
    if #DEEP_SCANNER.results.tools > 0 then
        text = text .. "🛠️ TOOLS (" .. #DEEP_SCANNER.results.tools .. "):\n"
        for _, tool in ipairs(DEEP_SCANNER.results.tools) do
            for _, key in ipairs(tool.keys) do
                text = text .. keyIndex .. ". [" .. key.type .. "] " .. tool.name .. "\n"
                text = text .. "   🔑 " .. key.name .. " = " .. key.value .. "\n"
                text = text .. "   📍 " .. key.path .. "\n\n"
                keyIndex = keyIndex + 1
            end
        end
    end
    
    -- Modules
    if #DEEP_SCANNER.results.modules > 0 then
        text = text .. "📦 MODULES (" .. #DEEP_SCANNER.results.modules .. "):\n"
        for _, module in ipairs(DEEP_SCANNER.results.modules) do
            for _, key in ipairs(module.keys) do
                text = text .. keyIndex .. ". [" .. key.type .. "] " .. module.name .. "\n"
                text = text .. "   🔍 " .. key.pattern .. "\n"
                text = text .. "   📝 " .. key.context .. "\n"
                text = text .. "   📍 " .. key.path .. "\n\n"
                keyIndex = keyIndex + 1
            end
        end
    end
    
    -- Values
    if #DEEP_SCANNER.results.values > 0 then
        text = text .. "💾 VALUES (" .. #DEEP_SCANNER.results.values .. "):\n"
        for _, value in ipairs(DEEP_SCANNER.results.values) do
            for _, key in ipairs(value.keys) do
                text = text .. keyIndex .. ". [" .. key.type .. "] " .. value.name .. "\n"
                text = text .. "   🔑 " .. value.value .. "\n"
                text = text .. "   📍 " .. value.path .. "\n\n"
                keyIndex = keyIndex + 1
            end
        end
    end
    
    -- Strings
    if #DEEP_SCANNER.results.strings > 0 then
        text = text .. "📝 STRINGS (" .. #DEEP_SCANNER.results.strings .. "):\n"
        for _, str in ipairs(DEEP_SCANNER.results.strings) do
            text = text .. keyIndex .. ". [" .. str.type .. "] " .. str.name .. "\n"
            text = text .. "   🔑 " .. str.value .. "\n"
            text = text .. "   📍 " .. str.path .. "\n\n"
            keyIndex = keyIndex + 1
        end
    end
    
    text = text .. "🔑 ====== END OF SCAN ======\n"
    text = text .. "🔍 Scanned by Deep Key Scanner\n"
    
    return text
end

-- 🎨 واجهة الهاتف
local function CREATE_SCANNER_UI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "DeepScannerUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- إطار في النصف
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.9, 0, 0.7, 0)
    frame.Position = UDim2.new(0.05, 0, 0.15, 0)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
    frame.BackgroundTransparency = 0.1
    frame.BorderSizePixel = 2
    frame.BorderColor3 = Color3.fromRGB(0, 200, 255)
    frame.Active = true
    frame.Draggable = true
    frame.Parent = screenGui
    
    -- العنوان
    local title = Instance.new("TextLabel")
    title.Text = "🔑 DEEP KEY SCANNER"
    title.Size = UDim2.new(1, 0, 0.1, 0)
    title.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 16
    title.Parent = frame
    
    -- زر المسح
    local scanBtn = Instance.new("TextButton")
    scanBtn.Name = "ScanButton"
    scanBtn.Text = "🔍 SCAN NOW"
    scanBtn.Size = UDim2.new(0.9, 0, 0.12, 0)
    scanBtn.Position = UDim2.new(0.05, 0, 0.12, 0)
    scanBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
    scanBtn.TextColor3 = Color3.new(1, 1, 1)
    scanBtn.Font = Enum.Font.GothamBlack
    scanBtn.TextSize = 18
    scanBtn.Parent = frame
    
    -- نتائج المسح (Scrolling Frame)
    local resultsFrame = Instance.new("ScrollingFrame")
    resultsFrame.Name = "ResultsFrame"
    resultsFrame.Size = UDim2.new(0.9, 0, 0.6, 0)
    resultsFrame.Position = UDim2.new(0.05, 0, 0.26, 0)
    resultsFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    resultsFrame.BorderSizePixel = 0
    resultsFrame.ScrollBarThickness = 8
    resultsFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    resultsFrame.Parent = frame
    
    -- زر نسخ الكل
    local copyAllBtn = Instance.new("TextButton")
    copyAllBtn.Text = "📋 نسخ كل المفاتيح"
    copyAllBtn.Size = UDim2.new(0.9, 0, 0.08, 0)
    copyAllBtn.Position = UDim2.new(0.05, 0, 0.88, 0)
    copyAllBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    copyAllBtn.TextColor3 = Color3.new(1, 1, 1)
    copyAllBtn.Font = Enum.Font.GothamBold
    copyAllBtn.TextSize = 14
    copyAllBtn.Parent = frame
    
    -- حقل النسخ
    local copyBox = Instance.new("TextBox")
    copyBox.Name = "CopyBox"
    copyBox.Size = UDim2.new(0.8, 0, 0.4, 0)
    copyBox.Position = UDim2.new(0.1, 0, 0.3, 0)
    copyBox.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    copyBox.TextColor3 = Color3.new(1, 1, 1)
    copyBox.Text = "📋 النتائج ستظهر هنا..."
    copyBox.TextWrapped = true
    copyBox.MultiLine = true
    copyBox.Visible = false
    copyBox.Parent = frame
    
    -- زر إخفاء
    local hideBtn = Instance.new("TextButton")
    hideBtn.Text = "❌ إخفاء"
    hideBtn.Size = UDim2.new(0.8, 0, 0.06, 0)
    hideBtn.Position = UDim2.new(0.1, 0, 0.72, 0)
    hideBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    hideBtn.Visible = false
    hideBtn.Parent = frame
    
    -- عرض النتائج في الـ ScrollingFrame
    local function displayResults()
        resultsFrame:ClearAllChildren()
        
        local yOffset = 5
        local keyIndex = 1
        
        local function addKeyToDisplay(keyData, sourceType, sourceName)
            local keyFrame = Instance.new("Frame")
            keyFrame.Size = UDim2.new(0.96, 0, 0, 80)
            keyFrame.Position = UDim2.new(0.02, 0, 0, yOffset)
            keyFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
            keyFrame.BorderSizePixel = 0
            
            -- رقم المفتاح
            local indexLabel = Instance.new("TextLabel")
            indexLabel.Text = keyIndex .. "."
            indexLabel.Size = UDim2.new(0.1, 0, 0.2, 0)
            indexLabel.Position = UDim2.new(0, 5, 0, 5)
            indexLabel.BackgroundTransparency = 1
            indexLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
            indexLabel.Font = Enum.Font.GothamBold
            indexLabel.TextSize = 12
            indexLabel.Parent = keyFrame
            
            -- النوع
            local typeLabel = Instance.new("TextLabel")
            typeLabel.Text = "[" .. (keyData.type or "KEY") .. "]"
            typeLabel.Size = UDim2.new(0.3, 0, 0.2, 0)
            typeLabel.Position = UDim2.new(0.12, 0, 0, 5)
            typeLabel.BackgroundTransparency = 1
            typeLabel.TextColor3 = Color3.fromRGB(0, 255, 255)
            typeLabel.Font = Enum.Font.Gotham
            typeLabel.TextSize = 10
            typeLabel.Parent = keyFrame
            
            -- الاسم
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Text = sourceName or keyData.name or "Unknown"
            nameLabel.Size = UDim2.new(0.7, 0, 0.2, 0)
            nameLabel.Position = UDim2.new(0.02, 0, 0.25, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.TextColor3 = Color3.new(1, 1, 1)
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextSize = 11
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
            nameLabel.Parent = keyFrame
            
            -- القيمة
            local valueLabel = Instance.new("TextLabel")
            valueLabel.Text = "🔑 " .. (keyData.value or keyData.context or "N/A")
            valueLabel.Size = UDim2.new(0.96, 0, 0.3, 0)
            valueLabel.Position = UDim2.new(0.02, 0, 0.5, 0)
            valueLabel.BackgroundTransparency = 1
            valueLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
            valueLabel.Font = Enum.Font.Gotham
            valueLabel.TextSize = 9
            valueLabel.TextXAlignment = Enum.TextXAlignment.Left
            valueLabel.TextWrapped = true
            valueLabel.Parent = keyFrame
            
            -- زر نسخ هذا المفتاح
            local copyKeyBtn = Instance.new("TextButton")
            copyKeyBtn.Text = "📋"
            copyKeyBtn.Size = UDim2.new(0.15, 0, 0.4, 0)
            copyKeyBtn.Position = UDim2.new(0.82, 0, 0.55, 0)
            copyKeyBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
            copyKeyBtn.Font = Enum.Font.GothamBold
            copyKeyBtn.TextSize = 12
            copyKeyBtn.Parent = keyFrame
            
            copyKeyBtn.MouseButton1Click:Connect(function()
                local copyText = "🔑 Key #" .. keyIndex .. "\n"
                copyText = copyText .. "📁 Type: " .. (keyData.type or "Unknown") .. "\n"
                copyText = copyText .. "📝 Name: " .. (sourceName or keyData.name or "Unknown") .. "\n"
                copyText = copyText .. "🔑 Value: " .. (keyData.value or keyData.context or "N/A") .. "\n"
                copyText = copyText .. "📍 Path: " .. (keyData.path or "Unknown")
                
                pcall(function()
                    setclipboard(copyText)
                    copyKeyBtn.Text = "✅"
                    task.wait(1)
                    copyKeyBtn.Text = "📋"
                end)
            end)
            
            keyFrame.Parent = resultsFrame
            yOffset = yOffset + 85
            keyIndex = keyIndex + 1
        end
        
        -- عرض Tools
        for _, tool in ipairs(DEEP_SCANNER.results.tools) do
            for _, key in ipairs(tool.keys) do
                addKeyToDisplay(key, tool.name)
            end
        end
        
        -- عرض Values
        for _, value in ipairs(DEEP_SCANNER.results.values) do
            for _, key in ipairs(value.keys) do
                addKeyToDisplay(key, value.name)
            end
        end
        
        -- عرض Strings
        for _, str in ipairs(DEEP_SCANNER.results.strings) do
            addKeyToDisplay(str, str.object or str.name)
        end
        
        resultsFrame.CanvasSize = UDim2.new(0, 0, 0, yOffset)
    end
    
    -- حدث زر المسح
    scanBtn.MouseButton1Click:Connect(function()
        if DEEP_SCANNER.scanning then
            scanBtn.Text = "⏳ جاري المسح..."
            return
        end
        
        scanBtn.Text = "⚡ جاري المسح المتعمق..."
        scanBtn.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
        
        task.spawn(function()
            local results = DEEP_SCAN_NOW()
            
            scanBtn.Text = "✅ تم المسح!"
            scanBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            
            -- عرض النتائج
            displayResults()
            
            task.wait(2)
            scanBtn.Text = "🔍 SCAN NOW"
            scanBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
        end)
    end)
    
    -- حدث نسخ الكل
    copyAllBtn.MouseButton1Click:Connect(function()
        local resultsText = CREATE_RESULTS_TEXT()
        
        copyAllBtn.Text = "📋 جاري النسخ..."
        
        task.spawn(function()
            pcall(function()
                setclipboard(resultsText)
                copyAllBtn.Text = "✅ تم النسخ!"
                
                -- عرض النص للنسخ اليدوي
                copyBox.Text = resultsText
                copyBox.Visible = true
                hideBtn.Visible = true
            end)
            
            task.wait(2)
            copyAllBtn.Text = "📋 نسخ كل المفاتيح"
        end)
    end)
    
    -- حدث إخفاء النص
    hideBtn.MouseButton1Click:Connect(function()
        copyBox.Visible = false
        hideBtn.Visible = false
    end)
    
    return screenGui
end

-- 🚀 التشغيل الرئيسي
task.spawn(function()
    wait(2)
    
    print("\n" .. string.rep("🔑", 50))
    print("🔑 DEEP KEY SCANNER ULTIMATE v10.0")
    print("⚡ يستخرج كل المفاتيح من قلب الماب")
    print("📱 مصمم للهاتف")
    print(string.rep("🔑", 50))
    
    -- إنشاء الواجهة
    CREATE_SCANNER_UI()
    
    print("\n" .. string.rep("✅", 40))
    print("✅ النظام جاهز!")
    print("🔍 اضغط SCAN NOW للمسح المتعمق")
    print("📋 اضغط 'نسخ كل المفاتيح' للنسخ")
    print("📱 اسحب الواجهة لتحريكها")
    print(string.rep("✅", 40))
    
    -- رسالة تأكيد
    task.spawn(function()
        wait(1)
        local notify = Instance.new("TextLabel")
        notify.Text = "✅ Deep Scanner Active!"
        notify.Size = UDim2.new(0.6, 0, 0.04, 0)
        notify.Position = UDim2.new(0.2, 0, 0.1, 0)
        notify.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
        notify.TextColor3 = Color3.new(1, 1, 1)
        notify.Font = Enum.Font.GothamBold
        notify.Parent = playerGui
        
        wait(3)
        notify:Destroy()
    end)
end)

print("\n✅ Deep Key Scanner Loaded!")
print("📱 Mobile: loadstring(game:HttpGet(''))()")
print("🔍 Scans: Keys, Tokens, Secrets, IDs, etc.")
