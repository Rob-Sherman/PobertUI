-- PobertUI v0.1
local addonName = ...
local pFrame = CreateFrame("Frame")
local tFrame = CreateFrame("Frame")

local uiBorders = CreateFrame("Frame", "PUIFrame", PlayerFrame)
uiBorders:SetSize(256, 256)
uiBorders:SetFrameStrata("LOW")
uiBorders:SetFrameLevel(3)

local targetBorders = CreateFrame("Frame", "PUIFrame", TargetFrame)
targetBorders:SetSize(256, 256)
targetBorders:SetFrameStrata("LOW")
targetBorders:SetFrameLevel(502)

-- Saved variables
-- PUI_DB = PUI_DB or {}

local CONFIG = {
    healthFont = "Fonts\\FRIZQT__.TTF",
    healthFontSize = 14,
    healthFontStyle = "OUTLINE",
    secondaryFontSize = 12,
    hiddenTextSize = 0.1,
    hiddenTextStyle = "NONE",
    playerWidth = 236,
    playerHeight = 65,
    manaBarHeight = 10,
    powerBarWidth = 280,
    powerBarHeight = 20,
    powerBarYOffset = -150,
    powerBarPadding = 35,
    secondaryPowerWidth = 248,
    secondaryPowerHeight = 18,
    tertiaryPowerWidth = 200,
    tertiaryPowerHeight = 10,
    cdmPadding = 5,
}

local primaryPower = ""
local secondaryPower = ""
local tertiaryPower = ""
local primaryTexture = ""
local secondaryTexture = ""
local tertiaryTexture = ""

local primaryBar
local secondaryBar
local tertiaryBar
local comboPoints

local barlayout = ""

local function SafeHide(obj)
    if obj then
        if obj.UnregisterAllEvents then
            obj:UnregisterAllEvents()
        end
        if obj.SetAlpha then
            obj:SetAlpha(0)
        end
        if obj.EnableMouse then
            obj:EnableMouse(false)
        end
    end
end

-- Fully hide elements that are safe to completely remove
local function FullHide(obj)
    if obj and obj.Hide then
        obj:Hide()
        obj:SetAlpha(0)
        obj.Show = obj.Hide
    end
end

local function Contains(table, element)
    for _, value in pairs(table) do
        if value == element then
            return true
        end
    end
    return false
end

local function ClearResourceBarBorder()
    if uiBorders.resourceBorder then
        uiBorders.resourceBorder:SetTexture(nil)
    end
end

local function CreateFrames()
    if not uiBorders.playerBorder then
        uiBorders.playerBorder = uiBorders:CreateTexture(nil, "OVERLAY", nil, 1)
        uiBorders.playerBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\UnitFrame2")
        uiBorders.playerBorder:SetPoint("TOPRIGHT", PlayerFrame, "TOPRIGHT", 7, 8)
    end

    if not targetBorders.targetBorder then
        targetBorders.targetBorder = targetBorders:CreateTexture(nil, "OVERLAY", nil, 0)
        targetBorders.targetBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\UnitFrame2")
        targetBorders.targetBorder:SetPoint("TOPLEFT", TargetFrame, "TOPLEFT", -7, 8)
        targetBorders.targetBorder:SetTexCoord(1, 0, 0, 1)
    end

    if not targetBorders.bg then
        targetBorders.bg = targetBorders:CreateTexture(nil, "BACKGROUND")
        targetBorders.bg:SetDrawLayer("BACKGROUND", -1)
        targetBorders.bg:SetPoint("TOPLEFT", TargetFrame, "TOPLEFT", -1, 1)
        targetBorders.bg:SetPoint("BOTTOMRIGHT", TargetFrame, "BOTTOMRIGHT", 1, -1)
        targetBorders.bg:SetTexture("Interface\\AddOns\\PobertUnitFrames\\Images\\PUF_BarTexture")
        targetBorders.bg:SetVertexColor(0.3, 0.3, 0.3, 0.7)
    end

    if not uiBorders.targetBorder then
        uiBorders.targetBorder = uiBorders:CreateTexture(nil, "OVERLAY", nil, 0)
        uiBorders.targetBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\UnitFrame2")
        uiBorders.targetBorder:SetPoint("TOPLEFT", TargetFrame, "TOPLEFT", -7, 8)
        uiBorders.targetBorder:SetTexCoord(1, 0, 0, 1)
    end

    if not uiBorders.targetBg then
        uiBorders.targetBg = uiBorders:CreateTexture(nil, "BACKGROUND")
        uiBorders.targetBg:SetDrawLayer("BACKGROUND", -1)
        uiBorders.targetBg:SetPoint("TOPLEFT", TargetFrame, "TOPLEFT", -1, 1)
        uiBorders.targetBg:SetPoint("BOTTOMRIGHT", TargetFrame, "BOTTOMRIGHT", 1, -1)
        uiBorders.targetBg:SetTexture("Interface\\AddOns\\PobertUnitFrames\\Images\\PUF_BarTexture")
        uiBorders.targetBg:SetVertexColor(0.3, 0.3, 0.3, 0.7)
    end
end

local function RepositionCooldownManager()
    local buffAnchor
    local essentialAnchor
    
    if barlayout == "Primary" then
        buffAnchor = primaryBar
        essentialAnchor = primaryBar
    elseif barlayout == "Secondary" then
        buffAnchor = secondaryBar
        essentialAnchor = primaryBar
    elseif barlayout == "Tertiary" then
        buffAnchor = primaryBar
        essentialAnchor = tertiaryBar
    elseif barlayout == "PrimaryCombo" then
        buffAnchor = comboPoints
        essentialAnchor = primaryBar
    elseif barlayout == "TertiaryCombo" then
        buffAnchor = comboPoints
        essentialAnchor = tertiaryBar
    end

    if BuffIconCooldownViewer then
        BuffIconCooldownViewer:ClearAllPoints()
        BuffIconCooldownViewer:SetPoint("BOTTOM", buffAnchor, "TOP", 0, CONFIG.cdmPadding)
    end

    if EssentialCooldownViewer then
        EssentialCooldownViewer:ClearAllPoints()
        EssentialCooldownViewer:SetPoint("TOP", essentialAnchor, "BOTTOM", 0, -CONFIG.cdmPadding)
    end
    if UtilityCooldownViewer then
        UtilityCooldownViewer:ClearAllPoints()
        UtilityCooldownViewer:SetPoint("TOP", EssentialCooldownViewer, "BOTTOM", 0, -CONFIG.cdmPadding)
    end
end

local function ColorResourceBars(bar, unit)
    local powerType = UnitPowerType(unit)
    if powerType == 0 then -- Mana
        bar:SetStatusBarColor(0, 0.4, 1, 1)
    elseif powerType == 1 then -- Rage
        bar:SetStatusBarColor(1, 0, 0, 1)
    elseif powerType == 2 then -- Focus
        bar:SetStatusBarColor(1, 0.5, 0.25, 1)
    elseif powerType == 3 then -- Energy
        bar:SetStatusBarColor(1, 1, 0, 1)
    elseif powerType == 6 then -- Runic Power
        bar:SetStatusBarColor(0, 0.82, 1, 1)
    elseif powerType == 7 then -- Soul Shards
        bar:SetStatusBarColor(0.5, 0.32, 0.55, 1)
    elseif powerType == 8 then -- Lunar Power
        bar:SetStatusBarColor(0.3, 0.52, 0.9, 1)
    elseif powerType == 9 then -- Holy Power
        bar:SetStatusBarColor(0.95, 0.9, 0.6, 1)
    elseif powerType == 11 then -- Maelstrom
        bar:SetStatusBarColor(0, 0.5, 1, 1)
    elseif powerType == 12 then -- Chi
        bar:SetStatusBarColor(0.71, 1, 0.92, 1)
    elseif powerType == 13 then -- Insanity
        bar:SetStatusBarColor(0.4, 0, 0.8, 1)
    elseif powerType == 16 then -- Arcane Charges
        bar:SetStatusBarColor(0.41, 0.8, 0.94, 1)
    elseif powerType == 17 then -- Fury (Demon Hunter)
        bar:SetStatusBarColor(0.79, 0.26, 0.99, 1)
    elseif powerType == 18 then -- Pain (Demon Hunter)
        bar:SetStatusBarColor(1, 0.61, 0, 1)
    elseif powerType == 19 then -- Essence (Evoker)
        bar:SetStatusBarColor(0.2, 0.58, 0.5, 1)
    else
        bar:SetStatusBarColor(1, 1, 1, 1)
    end
end

local function ClassResourceInfo()
    local specIndex = GetSpecialization()
    local specNumber, specName = nil, nil
    local _, class = UnitClass("player")

    if specIndex then
        specNumber, specName = GetSpecializationInfo(specIndex)
    end

    local oneBarSpecs = {
        63, 64, 256, 257, 263, 264, 270, 71, 72, 73, 577, 581, 253, 254, 255
    }

    local oneBarComboSpecs = {
        62, 265, 266, 267, 259, 260, 261, 65, 66, 70, 250, 251, 252, 269, 1467, 1468
    }

    local secondaryBarSpecs = {
        268, 
    }

    local tertiaryBarSpecs = {
        258, 262
    }

    local manaSpecs = {
        63, 64, 256, 257, 263, 264, 270
    }

    local rageSpecs = {
        71, 72, 73
    }

    local furySpecs = {
        577, 581
    }

    local focusSpecs = {
        253, 254, 255
    }

    -- Primary Bar
    if Contains(oneBarSpecs, specNumber) then
        primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"
        secondaryPower = nil
        secondaryTexture = nil
        tertiaryPower = nil
        tertiaryTexture = nil
        
        comboPoints = nil
        barlayout = "Primary"

        -- Mana only specs
        if Contains(manaSpecs, specNumber) then
            primaryPower = "Mana"
        end
                
        -- Rage only specs
        if Contains(rageSpecs, specNumber) then
            primaryPower = "Rage"
        end

        -- Focus only specs
        if Contains(focusSpecs, specNumber) then
            primaryPower = "Focus"
        end

        -- Fury only specs
        if Contains(furySpecs, specNumber) then
            primaryPower = "Fury"
            primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\statusbars\\DemonHunterFury2"
        end
    end

    -- Primary Combo
    if Contains(oneBarComboSpecs, specNumber) then
        primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"
        secondaryPower = nil
        secondaryTexture = nil
        tertiaryPower = nil
        tertiaryTexture = nil
        
        barlayout = "PrimaryCombo"

        -- Arcane Mage
        if specNumber == 62 then
            primaryPower = "Mana"
            comboPoints = MageArcaneChargesFrame
        end

        -- Warlocks
        if class == "WARLOCK" then
            primaryPower = "Mana"
            comboPoints = WarlockPowerFrame
        end

        -- Rogues
        if class == "ROGUE" then
            primaryPower = "Energy"
            comboPoints = RogueComboPointBarFrame

            local maxComboPoints = UnitPowerMax("player", Enum.PowerType.ComboPoints)
            local repositionAmount = (maxComboPoints - 5) * 10
        end

        -- Paladins
        if class == "PALADIN" then
            primaryPower = "Mana"
            comboPoints = PaladinPowerBarFrame
        end

        -- Death Knights
        if class == "DEATHKNIGHT" then
            primaryPower = "RunicPower"
            comboPoints = RuneFrame
        end

        -- Windwalker Monk
        if specNumber == 269 then
            primaryPower = "Energy"
            comboPoints = MonkHarmonyBarFrame
        end

        -- Devastation and Preservation Evoker
        if specNumber == 1467 or specNumber == 1468 then
            primaryPower = "Mana"
            comboPoints = EssencePlayerFrame
        end
    end

    -- Secondary Bar
    if specName == "Brewmaster" or specName == "Devourer" then
        -- WEIRD STUFF GOING ON IN HERE

        tertiaryPower = nil
        tertiaryTexture = nil

        barlayout = "Secondary"

        if specName == "Brewmaster" then
            primaryPower = "Energy"
            primaryTexture = ""
            secondaryPower = "Stagger"
            secondaryTexture = ""
        end

        if specName == "Devourer" then
            primaryPower = "Fury"
            primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\statusbars\\DemonHunterFury2"
            secondaryPower = ""
            secondaryTexture = ""
        end
    end

    -- Tertiary Bar
    if Contains(tertiaryBarSpecs, specNumber) then
        primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"
        secondaryPower = nil
        secondaryTexture = nil

        comboPoints = nil
        barlayout = "Tertiary"

        -- Shadow Priest
        if specNumber == 258 then
            primaryPower = "Insanity"
            primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\statusbars\\PriestInsanity1"
            tertiaryPower = "Mana"
            tertiaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"
        end

        -- Elemental Shaman
        if specNumber == 262 then
            primaryPower = "Maelstrom"
            primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\statusbars\\ShamanMaelstrom"
            tertiaryPower = "Mana"
            tertiaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"
        end
    end

    -- Tertiary Combo
    -- Augmentation Evoker
    if specNumber == 1473 then
        barlayout = "TertiaryCombo"

        secondaryPower = nil
        secondaryTexture = nil

        primaryPower = "Mana"
        primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\statusbars\\EvokerEbonMight"
        tertiaryPower = "EbonMight"
        tertiaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"

        comboPoints = EssencePlayerFrame
    end

    if class == "DRUID" then
        -- Check for current form
        local formID = GetShapeshiftFormID()
        local travelFormIDs = {
            3, 4, 27, 29
        }
        local boomkinIDs = {
            31, 32, 33, 34, 35
        }

        -- No Form
        if not formID then
            if specNumber == 102 then
                barlayout = "Secondary"

                primaryPower = "LunarPower"
                primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\statusbars\\DruidStarPower2"
                secondaryPower = nil
                secondaryTexture = nil
                tertiaryPower = "Mana"
                tertiaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"

                comboPoints = nil
            else
                barlayout = "Primary"

                primaryPower = "Mana"
                primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"
                secondaryPower = nil
                secondaryTexture = nil
                tertiaryPower = nil
                tertiaryTexture = nil

                comboPoints = nil
            end
        end

        -- Travel Form
        if Contains(travelFormIDs, formID) or formID == 2 or formID == 36 then
            barlayout = "Primary"

            primaryPower = "Mana"
            primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"
            secondaryPower = nil
            secondaryTexture = nil
            tertiaryPower = nil
            tertiaryTexture = nil

            comboPoints = nil
        end

        -- Cat Form
        if formID == 1 then
            barlayout = "TertiaryCombo"

            secondaryPower = nil
            secondaryTexture = nil

            primaryPower = "Energy"
            primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"
            tertiaryPower = "Mana"
            tertiaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"

            comboPoints = DruidComboPointBarFrame
        end

        -- Bear Form
        if formID == 5 then
            barlayout = "Tertiary"

            primaryPower = "Rage"
            primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"
            secondaryPower = nil
            secondaryTexture = nil
            tertiaryPower = "Mana"
            tertiaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"

            comboPoints = nil
        end

        if Contains(boomkinIDs, formID) then
            barlayout = "Secondary"

            primaryPower = "LunarPower"
            primaryTexture = "Interface\\AddOns\\PobertUI\\Images\\statusbars\\DruidStarPower2"
            secondaryPower = nil
            secondaryTexture = nil
            tertiaryPower = "Mana"
            tertiaryTexture = "Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture"

            comboPoints = nil
        end
    end


end

-- Player Frame
local function SetupPlayerFrame()
    if not PlayerFrame or not PlayerFrame.PlayerFrameContainer then return end

    PlayerFrame:SetSize(CONFIG.playerWidth, CONFIG.playerHeight)
    PlayerFrame:SetHitRectInsets(0,0,0,0)
    PlayerFrame:ClearAllPoints()
    PlayerFrame:SetPoint("TOPRIGHT", primaryBar, "TOPLEFT", -CONFIG.powerBarPadding, 0)

    -- Hide default player frame elements
    local function HidePlayerElements()
        SafeHide(PlayerName)
        SafeHide(PlayerLevelText)
        SafeHide(PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual.PlayerPortraitCornerIcon)
        PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture:ClearAllPoints()
        SafeHide(PlayerFrame.PlayerFrameContainer)
        FullHide(PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer.HealthBarMask)
    end
    HidePlayerElements()

    -- Setup health bar
    local function SetupHealthBar()
        local container = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer
        if not container then return end
        
        local healthBar = container.HealthBar
        local playerHealth = container.RightText
        local percentHealth = container.LeftText
        local fullText = container.HealthBarText
        local hitIndicator = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HitIndicator
        local hitText = hitIndicator.HitText

        -- Health bar styling
        if healthBar then
            healthBar:ClearAllPoints()
            healthBar:SetPoint("TOPLEFT", PlayerFrame, "TOPLEFT", 0, 0)
            healthBar:SetPoint("BOTTOMRIGHT", PlayerFrame, "BOTTOMRIGHT", 0, 0)

            local _, class = UnitClass("player")
            if not class then return end
            local classR, classG, classB = GetClassColor(class)
            healthBar:SetStatusBarColor(classR, classG, classB, 1)
            healthBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")

            -- Health bar background
            if not healthBar.bg then
                healthBar.bg = healthBar:CreateTexture(nil, "BACKGROUND")
                healthBar.bg:SetPoint("TOPLEFT", healthBar, "TOPLEFT", -2.5, 0)
                healthBar.bg:SetPoint("BOTTOMRIGHT", healthBar, "BOTTOMRIGHT", 0, -1.5)
                healthBar.bg:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
                healthBar.bg:SetVertexColor(0.3, 0.3, 0.3, 1)
            end
        end 

        -- Animated loss texture
        if container.PlayerFrameHealthBarAnimatedLoss then
            container.PlayerFrameHealthBarAnimatedLoss:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        end
        if healthBar.MyHealPredictionBar then
            healthBar.MyHealPredictionBar.Fill:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        end
        if healthBar.OverAbsorbGlow then
            
        end


        -- Text setup
        local function StyleHealthText()
            if playerHealth then
                playerHealth:SetFont(CONFIG.healthFont, CONFIG.healthFontSize, CONFIG.healthFontStyle)
                playerHealth:ClearAllPoints()
                playerHealth:SetPoint("RIGHT", percentHealth, "LEFT", -20, 0)
            end

            if percentHealth then
                percentHealth:SetFont(CONFIG.healthFont, CONFIG.healthFontSize, CONFIG.healthFontStyle)
                percentHealth:ClearAllPoints()
                percentHealth:SetPoint("RIGHT", PlayerFrame, "RIGHT", -15, 0)
            end
            
            if fullText then
                fullText:SetFont(CONFIG.healthFont, CONFIG.healthFontSize, CONFIG.healthFontStyle)
                fullText:ClearAllPoints()
                fullText:SetPoint("RIGHT", PlayerFrame, "RIGHT", -15, 0)
            end

            if hitIndicator then
                hitIndicator:SetScale(.6)
            end

            if hitText then
                hitText:SetFont(CONFIG.healthFont, CONFIG.healthFontSize+16, CONFIG.healthFontStyle)
                hitText:ClearAllPoints()
                hitText:SetPoint("LEFT", PlayerFrame, "LEFT", 25, 0)
            end
        end
        StyleHealthText()

        local function ExtraPlayerIcons()
            local playerContextual = PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual
            local rest = playerContextual.PlayerRestLoop
            if rest and rest.RestTexture then
                rest.RestTexture:ClearAllPoints()
                rest.RestTexture:SetPoint("TOPLEFT", PlayerFrame, "TOPRIGHT", 2, 0)
            end
            local attackIcon = playerContextual.AttackIcon
            if attackIcon then
                attackIcon:ClearAllPoints()
                attackIcon:SetPoint("CENTER", PlayerFrame, "BOTTOMLEFT", -2, 0)
            end   
            
            local leaderIcon = playerContextual.LeaderIcon
            if leaderIcon then
                leaderIcon:ClearAllPoints()
                leaderIcon:SetPoint("BOTTOMLEFT", PlayerFrame, "TOPLEFT", 0, 1)
            end
            local pvpIcon = playerContextual.PVPIcon
            if pvpIcon then
                pvpIcon:SetScale(0.6)
                pvpIcon:ClearAllPoints()
                --pvpIcon:SetPoint("CENTER", PlayerFrame, "BOTTOMLEFT", 0, 0)
                pvpIcon:SetPoint("CENTER", PlayerFrame, "BOTTOMRIGHT", 0, 0)
            end

        end
        ExtraPlayerIcons()
    end
    SetupHealthBar()

    -- Create border texture
end

-- Target Frame 
local function SetupTargetFrame()
    -- Don't update bars if no target
    if not UnitExists("target") then return end

    SafeHide(TargetFrame.TargetFrameContainer)
    FullHide(TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBarMask)
    FullHide(TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar.ManaBarMask)
    TargetFrame.TargetFrameContainer.FrameTexture:SetSize(CONFIG.playerWidth - 15, CONFIG.playerHeight + 25)

    -- Hides Target Auras
    --TargetFrame.TargetFrameContainer.FrameTexture:ClearAllPoints()

    -- Use FullHide for visual elements
    FullHide(TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor)

    TargetFrame:SetSize(CONFIG.playerWidth, CONFIG.playerHeight)
    TargetFrame:SetHitRectInsets(0,0,0,0)

    TargetFrame:ClearAllPoints()
    TargetFrame:SetPoint("TOPLEFT", primaryBar, "TOPRIGHT", CONFIG.powerBarPadding, 0)

    local container = TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer
    if not container then return end
    
    local targetHealth = container.RightText
    local percentHealth = container.LeftText
    
    if targetHealth then
        targetHealth:SetFont(CONFIG.healthFont, CONFIG.healthFontSize, CONFIG.healthFontStyle)
        targetHealth:ClearAllPoints()
        targetHealth:SetPoint("RIGHT", percentHealth, "LEFT", -15, 0)
    end
    if percentHealth then
        percentHealth:SetFont(CONFIG.healthFont, CONFIG.healthFontSize, CONFIG.healthFontStyle)
        percentHealth:ClearAllPoints()
        percentHealth:SetPoint("RIGHT", TargetFrame, "RIGHT", -15, 0)
    end
    
    local function StyleNameBar()
        local targetNameBar = TargetFrame.TargetFrameContent.TargetFrameContentMain
        if targetNameBar then
            local targetName = targetNameBar.Name
            local targetLevel = targetNameBar.LevelText
            if targetName then
                targetName:ClearAllPoints()
                targetName:SetPoint("LEFT", TargetFrame, "LEFT", 15, 0)
                targetName:SetFont(CONFIG.healthFont, CONFIG.healthFontSize, CONFIG.healthFontStyle)
                targetName:SetTextColor(1, 1, 1, 1)
                targetName:SetShadowColor(0, 0, 0, 0)
            end
            if targetLevel then
                targetLevel:ClearAllPoints()
                targetLevel:SetPoint("LEFT", TargetFrame, "LEFT", 15, 18)
                targetLevel:SetFont(CONFIG.healthFont, 10, CONFIG.healthFontStyle)
                targetLevel:SetTextColor(1, 1, 1, 1)
                targetLevel:SetShadowColor(0, 0, 0, 0)
            end
        end
    end
    StyleNameBar()

    local function StyleContextual()
        local targetContextual = TargetFrame.TargetFrameContent.TargetFrameContentContextual
        local deadText = container.DeadText
        if deadText then
            deadText:ClearAllPoints()
            deadText:SetPoint("RIGHT", TargetFrame, "RIGHT", -25, 0)
        end

        if targetContextual then
            local highLevel = targetContextual.HighLevelTexture
            local pvpIcon = targetContextual.PvpIcon
            local leaderIcon = targetContextual.LeaderIcon
            local petBattleIcon = targetContextual.PetBattleIcon
            local prestigeBadge = targetContextual.PrestigeBadge
            local prestigePortrait = targetContextual.PrestigePortrait

            if highLevel then
                highLevel:ClearAllPoints()
                highLevel:SetPoint("LEFT", TargetFrame, "LEFT", 15, 18)
            end
            if pvpIcon then
                pvpIcon:SetScale(0.6)
                pvpIcon:ClearAllPoints()
                pvpIcon:SetPoint("CENTER", TargetFrame, "BOTTOMLEFT", 0, 0)
            end
            if prestigeBadge then
                prestigeBadge:SetScale(0.6)
                prestigeBadge:ClearAllPoints()
                prestigeBadge:SetPoint("CENTER", TargetFrame, "BOTTOMLEFT", 0, 0)
                prestigePortrait:SetScale(0.6)
                prestigePortrait:ClearAllPoints()
                prestigePortrait:SetPoint("CENTER", TargetFrame, "BOTTOMLEFT", 0, 0)
            end
            if leaderIcon then
                leaderIcon:ClearAllPoints()
                leaderIcon:SetPoint("BOTTOMRIGHT", TargetFrame, "TOPRIGHT", 0, 2)
            end
            if petBattleIcon then
                petBattleIcon:ClearAllPoints()
                petBattleIcon:SetPoint("CENTER", TargetFrame, "BOTTOMRIGHT", 0, 0)
            end
        end
    end
    StyleContextual()
    
    -- Setup health and mana bars
    local healthBar = TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar
    local manaBar = TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar
    
    if not healthBar or not manaBar then return end
    
    -- Position bars with padding to match visuals
    healthBar:ClearAllPoints()
    healthBar:SetPoint("TOPLEFT", TargetFrame, "TOPLEFT", 0, 0)
    healthBar:SetPoint("BOTTOMRIGHT", TargetFrame, "BOTTOMRIGHT", 0, 10)

    
    if not healthBar.bg then
        healthBar.bg = healthBar:CreateTexture(nil, "BACKGROUND")
        healthBar.bg:SetDrawLayer("BACKGROUND", -1)
        healthBar.bg:SetPoint("TOPLEFT", healthBar, "TOPLEFT", -1, 1)
        healthBar.bg:SetPoint("BOTTOMRIGHT", healthBar, "BOTTOMRIGHT", 1, -1)
        healthBar.bg:SetTexture("Interface\\AddOns\\PobertUnitFrames\\Images\\PUF_BarTexture")
        healthBar.bg:SetVertexColor(0.3, 0.3, 0.3, 1)
    end
    
    manaBar:ClearAllPoints()
    manaBar:SetPoint("TOPLEFT", healthBar, "BOTTOMLEFT", 0, 0)
    manaBar:SetSize(CONFIG.playerWidth, CONFIG.manaBarHeight)
    manaBar:SetFrameLevel(502)
    
    -- Color health bar based on unit type
    if healthBar.HealthBarTexture then
        healthBar.HealthBarTexture:SetTexture("Interface\\AddOns\\PobertUnitFrames\\Images\\PUF_BarTexture")
    end
    
    if UnitIsPlayer("target") then
        local _, class = UnitClass("target")
        if class then
            local classR, classG, classB = GetClassColor(class)
            healthBar:SetStatusBarColor(classR, classG, classB, 1)
        end
    else
        local reaction = UnitReaction("target", "player")
        if reaction then
            if reaction <= 3 then
                healthBar:SetStatusBarColor(0.8, 0.1, 0.1, 1)
            elseif reaction <= 4 then
                healthBar:SetStatusBarColor(1, 0.96, 0.41, 1)
            else
                healthBar:SetStatusBarColor(0.25, 0.75, 0.1, 1)
            end
        end
    end
    
    -- Color mana bar based on power type and apply texture once
    if manaBar.ManaBarTexture then
        manaBar.ManaBarTexture:SetTexture("Interface\\AddOns\\PobertUnitFrames\\Images\\PUF_BarTexture")
    end
    -- Set mana text positioning
    if manaBar.RightText then
        manaBar.RightText:ClearAllPoints()
        manaBar.RightText:SetPoint("RIGHT", manaBar, "RIGHT", -15, 0)
    end
    if manaBar.LeftText then
        manaBar.LeftText:ClearAllPoints()
        manaBar.LeftText:SetPoint("LEFT", manaBar, "LEFT", 15, 0)
    end
    
    ColorResourceBars(manaBar, "target")

end

-- Setup Target of Target Frame
local function SetupTargetOfTargetFrame()
    if not TargetFrameToT then return end

    FullHide(TargetFrameToT.FrameTexture)
    FullHide(TargetFrameToT.Portrait)
    FullHide(TargetFrameToT.HealthBar.HealthBarMask)
    FullHide(TargetFrameToT.ManaBar)

    TargetFrameToT:ClearAllPoints()
    TargetFrameToT:SetPoint("TOPLEFT", TargetFrame, "TOPRIGHT", 12, -2)

    TargetFrameToT:SetSize(100,20)

    TargetFrameToT:SetHitRectInsets(0,0,0,0)

    local healthBar = TargetFrameToT.HealthBar
    --healthBar:SetSize(100, 20)
    healthBar:ClearAllPoints()
    --healthBar:SetPoint("TOPLEFT", TargetFrameToT, "TOPLEFT", 0, -7)
    healthBar:SetPoint("TOPLEFT", TargetFrameToT, "TOPLEFT", 0, 0)
    healthBar:SetPoint("BOTTOMRIGHT", TargetFrameToT, "BOTTOMRIGHT", 0, 0)
    healthBar:SetStatusBarTexture("Interface\\AddOns\\PobertUnitFrames\\Images\\PUF_BarTexture")
    healthBar:SetFrameLevel(504)

    if UnitIsPlayer("targettarget") then
        local _, class = UnitClass("targettarget")
        if class then
            local classR, classG, classB = GetClassColor(class)
            healthBar:SetStatusBarColor(classR, classG, classB, 1)
        end
    else
        local reaction = UnitReaction("targettarget", "player")
        if reaction then
            if reaction <= 3 then
                healthBar:SetStatusBarColor(0.8, 0.1, 0.1, 1)
            elseif reaction <= 4 then
                healthBar:SetStatusBarColor(1, 0.96, 0.41, 1)
            else
                healthBar:SetStatusBarColor(0.25, 0.75, 0.1, 1)
            end
        end
    end

    if not healthBar.bg then
        healthBar.bg = healthBar:CreateTexture(nil, "BACKGROUND")
        healthBar.bg:SetDrawLayer("BACKGROUND", -1)
        healthBar.bg:SetPoint("TOPLEFT", healthBar, "TOPLEFT", -1, 1)
        healthBar.bg:SetPoint("BOTTOMRIGHT", healthBar, "BOTTOMRIGHT", 1, -1)
        healthBar.bg:SetTexture("Interface\\AddOns\\PobertUnitFrames\\Images\\PUF_BarTexture")
        healthBar.bg:SetVertexColor(0.3, 0.3, 0.3, 1)
    end


    local nameText = TargetFrameToT.Name
    nameText:ClearAllPoints()
    nameText:SetPoint("BOTTOM", healthBar, "TOP", 0, 2)
    nameText:SetJustifyH("CENTER")

end

local function SetupPetFrame()
    if not PetFrame then return end

    SafeHide(PetFrame.PortraitMask)
    SafeHide(PetPortrait)
    SafeHide(PetFrameTexture)

    PetFrame:SetHitRectInsets(0,0,0,0)

    PetFrame:SetSize(100, 30)
    PetFrame:ClearAllPoints()
    PetFrame:SetPoint("TOPRIGHT", PlayerFrame, "TOPLEFT", -12, -2)

    if not PetFrame.bg then
        PetFrame.bg = PetFrame:CreateTexture(nil, "BACKGROUND")
        PetFrame.bg:SetDrawLayer("BACKGROUND", -1)
        PetFrame.bg:SetPoint("TOPLEFT", PetFrame, "TOPLEFT", -1, 1)
        PetFrame.bg:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", 1, -1)
        PetFrame.bg:SetTexture("Interface\\AddOns\\PobertUnitFrames\\Images\\PUF_BarTexture")
        PetFrame.bg:SetVertexColor(0.3, 0.3, 0.3, 1)
    end

    PetName:ClearAllPoints()
    PetName:SetPoint("BOTTOM", PetFrame, "TOP", 0, 2)
    PetName:SetJustifyH("CENTER")

    PetFrameHealthBar:ClearAllPoints()
    PetFrameHealthBar:SetPoint("TOPLEFT", PetFrame, "TOPLEFT", 0, 0)
    PetFrameHealthBar:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", 0, 10)
    PetFrameHealthBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
    PetFrameHealthBar:SetStatusBarColor(0.25, 0.75, 0.1, 1)

    PetFrameManaBar:ClearAllPoints()
    PetFrameManaBar:SetPoint("TOPLEFT", PetFrameHealthBar, "BOTTOMLEFT", 0, 0)
    PetFrameManaBar:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", 0, 0)
    PetFrameManaBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")

    ColorResourceBars(PetFrameManaBar, "pet")

    --PetHitIndicator:SetScale(0.4)
    FullHide(PetHitIndicator)
    FullHide(PetAttackModeTexture)
    FullHide(PetFrameHealthBarMask)
    FullHide(PetFrameManaBarMask)

end

local function CreateResourceBars()
    local specIndex = GetSpecialization()
    local specNumber, specName = nil, nil
    local _, class = UnitClass("player")
    local manaBarArea = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea
    local manaBar = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar

    if primaryBar then primaryBar:Hide() end
    if secondaryBar then secondaryBar:Hide() end
    if tertiaryBar then tertiaryBar:Hide() end


    if specIndex then
        specNumber, specName = GetSpecializationInfo(specIndex)
    end

    local manaSpecs = {
        63, 64, 256, 257, 263, 264, 270
    }

    local rageSpecs = {
        71, 72, 73
    }

    local furySpecs = {
        577, 581
    }

    local focusSpecs = {
        253, 254, 255
    }


    local function MovePrimaryBar(power, maxpower)
        if manaBarArea then
            SafeHide(manaBarArea)
        end

        -- Create bar if it doesn't exist
        if not primaryBar then
            primaryBar = CreateFrame("StatusBar", "PUIPrimaryBar", PlayerFrame)
            primaryBar:SetSize(CONFIG.powerBarWidth, CONFIG.powerBarHeight)
            primaryBar:SetPoint("CENTER", UIParent, "CENTER", 0, CONFIG.powerBarYOffset)
        
            -- Create Background
            local bg = primaryBar:CreateTexture(nil, "BACKGROUND")
            bg:SetPoint("TOPLEFT", primaryBar, "TOPLEFT", 0, 0)
            bg:SetPoint("BOTTOMRIGHT", primaryBar, "BOTTOMRIGHT", 1, -2)
            bg:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            bg:SetVertexColor(0.3, 0.3, 0.3, 0.75)
            -- primaryBar.bg = bg
            
            -- Create and Style Text
            primaryBar.text = primaryBar:CreateFontString(nil, "OVERLAY")
            primaryBar.text:SetFont(CONFIG.healthFont, CONFIG.healthFontSize, CONFIG.healthFontStyle)
            primaryBar.text:SetPoint("CENTER", primaryBar, "CENTER", 0, 0)
            primaryBar.text:SetTextColor(1, 1, 1, 1)
        end

        if not uiBorders.resourceBorder then
            uiBorders.resourceBorder = uiBorders:CreateTexture(nil, "OVERLAY", nil, 5)
            uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)
        end

        --local powerType, powerToken = UnitPowerType("player")
        --local power = UnitPower("player")
        --local powerMax = UnitPowerMax("player")

        if maxpower and maxpower > 0 then
            primaryBar:SetMinMaxValues(0, maxpower)
            primaryBar:SetValue(power)
            primaryBar.text:SetText(power)


            primaryBar:Show()
        else
            primaryBar:Hide()
        end
    end

    local function MoveSecondaryBar()
        -- Create bar if it doesn't exist
        if not secondaryBar then
            secondaryBar = CreateFrame("StatusBar", "PUISecondaryBar", PlayerFrame)
            secondaryBar:SetSize(CONFIG.secondaryPowerWidth, CONFIG.secondaryPowerHeight)
            secondaryBar:SetPoint("BOTTOM", primaryBar, "TOP", 0, 2)

            -- Create Background
            local bg = secondaryBar:CreateTexture(nil, "BACKGROUND")
            bg:SetPoint("TOPLEFT", secondaryBar, "TOPLEFT", 0, 0)
            bg:SetPoint("BOTTOMRIGHT", secondaryBar, "BOTTOMRIGHT", 0, 0)
            bg:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            bg:SetVertexColor(0.3, 0.3, 0.3, 0.75)
            -- primaryBar.bg = bg
            
            -- Create and Style Text
            secondaryBar.text = secondaryBar:CreateFontString(nil, "OVERLAY")
            secondaryBar.text:SetFont(CONFIG.healthFont, CONFIG.secondaryFontSize, CONFIG.healthFontStyle)
            secondaryBar.text:SetPoint("CENTER", secondaryBar, "CENTER", 0, 0)
            secondaryBar.text:SetTextColor(1, 1, 1, 1)
        end

        if secondaryBar.Spark then
            secondaryBar.Spark:SetTexture(nil)
        end
        if secondaryBar.Ready then
            secondaryBar.Ready:SetTexture(nil)
        end

        if class == "DEMONHUNTER" then
            if DemonHunterSoulFragmentsBar then
                local bar = DemonHunterSoulFragmentsBar
                --SafeHide(bar)
                bar:ClearAllPoints()
                local power = bar:GetValue()
                local powerMax = select(2, bar:GetMinMaxValues())

                secondaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\PriestInsanity3")

                if powerMax == 50 then
                    secondaryBar:SetStatusBarColor(1, 1, 1, 1)
                else
                    secondaryBar:SetStatusBarColor(0.5, 0.5, 1, 1)
                end

                
                local function Spark()
                    if not secondaryBar.Spark then
                        secondaryBar.Spark = secondaryBar:CreateTexture(nil, "OVERLAY")
                        secondaryBar.Spark:SetSize(CONFIG.secondaryPowerHeight, CONFIG.secondaryPowerHeight+2)
                        secondaryBar.Spark:SetBlendMode("ADD")

                        secondaryBar.Spark:SetPoint("RIGHT", secondaryBar:GetStatusBarTexture(), "RIGHT", 1, 0)
                    end

                    if power > 0 then
                        secondaryBar.Spark:SetTexture("Interface\\AddOns\\PobertUI\\Images\\Spark")
                        if power < 3 then
                            secondaryBar.Spark:SetWidth(10)
                        else
                            secondaryBar.Spark:SetWidth(CONFIG.secondaryPowerHeight)
                        end
                    else
                        secondaryBar.Spark:SetTexture(nil)
                    end

                    if powerMax == 50 then
                        secondaryBar.Spark:SetVertexColor(1, 0.7, 1, 1)
                    else
                        secondaryBar.Spark:SetVertexColor(0.7, 0.7, 1, 1)
                    end

                end
                Spark()

                local function Ready()
                    if not secondaryBar.Ready then
                        secondaryBar.Ready = secondaryBar:CreateTexture(nil, "OVERLAY")
                        secondaryBar.Ready:SetSize(CONFIG.secondaryPowerWidth -6, CONFIG.secondaryPowerHeight-4)
                        secondaryBar.Ready:SetVertexColor(1, 0.7, 1, 1)
                        secondaryBar.Ready:SetBlendMode("ADD")

                        secondaryBar.Ready:SetPoint("CENTER", secondaryBar, "CENTER", 0, 0)
                    end
                    if power == powerMax then
                        secondaryBar.Ready:SetTexture("Interface\\AddOns\\PobertUI\\Images\\Ready")
                    else
                        secondaryBar.Ready:SetTexture(nil)
                    end

                    if powerMax == 50 then
                        secondaryBar.Ready:SetVertexColor(1, 0.7, 1, 1)
                    else
                        secondaryBar.Ready:SetVertexColor(0.7, 0.7, 1, 1)
                    end

                end
                Ready()


                if powerMax and powerMax > 0 then
                    secondaryBar:SetMinMaxValues(0, powerMax)
                    secondaryBar:SetValue(power)
                    secondaryBar.text:SetText(power)

                    secondaryBar:Show()
                else
                    secondaryBar:Hide()
                end
            end
        end

        if class == "MONK" then
            if MonkStaggerBar then
                local bar = MonkStaggerBar
                SafeHide(bar)
                local power = UnitStagger("player") or 0
                local powerMax = UnitHealthMax("player") or 1

                local staggerPercent = (power / powerMax) * 100
                if staggerPercent >= 60 then
                    secondaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\MonkStagger2")
                elseif staggerPercent >= 30 then
                    secondaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\MonkStagger3")
                else
                    secondaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\MonkStagger1")

                end
                

                secondaryBar:SetStatusBarColor(1,1,1,1)


        
                if powerMax and powerMax > 0 then
                    secondaryBar:SetMinMaxValues(0, powerMax)
                    secondaryBar:SetValue(power)
                    secondaryBar.text:SetText(power)

                    secondaryBar:Show()
                else
                    secondaryBar:Hide()
                end

            end
            
        end
    end

    local function MoveTertiaryBar()
        local currentMana = UnitPower("player", Enum.PowerType.Mana)
        local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)

        if not tertiaryBar then
            tertiaryBar = CreateFrame("StatusBar", "PUITertiaryBar", PlayerFrame)
            tertiaryBar:SetSize(CONFIG.secondaryPowerWidth, CONFIG.secondaryPowerHeight)
            tertiaryBar:SetPoint("TOP", primaryBar, "BOTTOM", 0, -2)
            tertiaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            tertiaryBar:SetStatusBarColor(0.2,0.5,1,1)


            -- Create Background
            local bg = tertiaryBar:CreateTexture(nil, "BACKGROUND")
            bg:SetPoint("TOPLEFT", tertiaryBar, "TOPLEFT", 0, 0)
            bg:SetPoint("BOTTOMRIGHT", tertiaryBar, "BOTTOMRIGHT", 0, 0)
            bg:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            bg:SetVertexColor(0.3, 0.3, 0.3, 0.75)
            
            -- Create and Style Text
            tertiaryBar.text = tertiaryBar:CreateFontString(nil, "OVERLAY")
            tertiaryBar.text:SetFont(CONFIG.healthFont, CONFIG.secondaryFontSize, CONFIG.healthFontStyle)
            tertiaryBar.text:SetPoint("CENTER", tertiaryBar, "CENTER", 0, 0)
            tertiaryBar.text:SetTextColor(1, 1, 1, 1)
        end

            uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, -5)

        if specName == "Augmentation" then
            local currentEbon = EvokerEbonMightBar:GetValue()
            local maxEbon = select(2, EvokerEbonMightBar:GetMinMaxValues())
            local abreviatedEbon = string.format("%.1f", currentEbon)

            if maxEbon then
                tertiaryBar:SetMinMaxValues(0, maxEbon)
                tertiaryBar:SetValue(currentEbon)
                tertiaryBar.text:SetText(abreviatedEbon)

                tertiaryBar:Show()
            else
                tertiaryBar:Hide()
            end
        else
            if maxMana and maxMana > 0 then
                tertiaryBar:SetMinMaxValues(0, maxMana)
                tertiaryBar:SetValue(currentMana)
                tertiaryBar.text:SetText(currentMana)

                tertiaryBar:Show()
            else
                tertiaryBar:Hide()
            end
        end



    end

    local function SetupComboPoints()

    end

    if Contains(manaSpecs, specNumber) then
        local currentMana = UnitPower("player", Enum.PowerType.Mana)
        local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)

        -- Move Mana Bar
        MovePrimaryBar(currentMana, maxMana)

        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(0.2,0.5,1,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

        barlayout = "Primary"
    end

    if Contains(rageSpecs, specNumber) then
        local currentRage = UnitPower("player", Enum.PowerType.Rage)
        local maxRage = UnitPowerMax("player", Enum.PowerType.Rage)
        -- Move Rage Bar
        MovePrimaryBar(currentRage, maxRage)

        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(1,0.2,0.2,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

        barlayout = "Primary"
    end

    if Contains(focusSpecs, specNumber) then
        local currentFocus = UnitPower("player", Enum.PowerType.Focus)
        local maxFocus = UnitPowerMax("player", Enum.PowerType.Focus)
        -- Move Focus Bar
        MovePrimaryBar(currentFocus, maxFocus)

        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(1,0.5,0.25,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

        barlayout = "Primary"
    end

    if Contains(furySpecs, specNumber) then
        local currentFury = UnitPower("player", Enum.PowerType.Fury)
        local maxFury = UnitPowerMax("player", Enum.PowerType.Fury)
        -- Move Fury Bar
        MovePrimaryBar(currentFury, maxFury)
        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\DemonHunterFury2")

        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

        barlayout = "Primary"
    end

    -- Arcane Mage
    if specNumber == 62 then
        local currentMana = UnitPower("player", Enum.PowerType.Mana)
        local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)

        -- Move Mana Bar
        MovePrimaryBar(currentMana, maxMana)

        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(0.2,0.5,1,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

        -- Check Current and Max Arcane Charges
        if MageArcaneChargesFrame then
            MageArcaneChargesFrame:ClearAllPoints()
            MageArcaneChargesFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 10)
        end

        comboPoints = MageArcaneChargesFrame
        barlayout = "PrimaryCombo"
    end

    if class == "WARLOCK" then
        local currentMana = UnitPower("player", Enum.PowerType.Mana)
        local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)

        -- Move Mana Bar
        MovePrimaryBar(currentMana, maxMana)

        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(0.2,0.5,1,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

        -- Check for Current and Max Soul Shards
        if WarlockPowerFrame then
            WarlockPowerFrame:ClearAllPoints()
            WarlockPowerFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 10)
        end

        comboPoints = WarlockPowerFrame
        barlayout = "PrimaryCombo"
    end

    if class == "ROGUE" then
        local currentEnergy = UnitPower("player", Enum.PowerType.Energy)
        local maxEnergy = UnitPowerMax("player", Enum.PowerType.Energy)

        -- Move Energy Bar
        MovePrimaryBar(currentEnergy, maxEnergy)

        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(1,0.9,0.3,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

        -- Check for Combo Points
        if RogueComboPointBarFrame then
            local maxComboPoints = UnitPowerMax("player", Enum.PowerType.ComboPoints)
            local repositionAmount = (maxComboPoints - 5) * 10
            RogueComboPointBarFrame:ClearAllPoints()
            RogueComboPointBarFrame:SetPoint("BOTTOM", primaryBar, "TOP", repositionAmount, 10)
        end

        comboPoints = RogueComboPointBarFrame
        barlayout = "PrimaryCombo"
    end

    if class == "PALADIN" then
        -- Move Mana Bar
        local currentMana = UnitPower("player", Enum.PowerType.Mana)
        local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)
        MovePrimaryBar(currentMana, maxMana)
        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(0.2,0.5,1,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

        -- Check for Current and Max Holy Power
        if PaladinPowerBarFrame then
            PaladinPowerBarFrame:ClearAllPoints()
            PaladinPowerBarFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 5)
        end

        comboPoints = PaladinPowerBarFrame
        barlayout = "PrimaryCombo"
    end

    -- Shadow Priest
    if specNumber == 258 then
        -- Move Insanity Bar
        local currentInsanity = UnitPower("player", Enum.PowerType.Insanity)
        local maxInsanity = UnitPowerMax("player", Enum.PowerType.Insanity)
        MovePrimaryBar(currentInsanity, maxInsanity)
        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\PriestInsanity1")
        primaryBar:SetStatusBarColor(1,1,1,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\TertiaryBar2")

        -- Move Mana Bar
        if AlternatePowerBar then
            SafeHide(AlternatePowerBar)
        end

        MoveTertiaryBar()

        barlayout = "Tertiary"
    end

    -- Summoned units bar
    if TotemFrame then
        TotemFrame:ClearAllPoints()
        TotemFrame:SetPoint("TOPRIGHT", PlayerFrame, "BOTTOMRIGHT", 0 , -2)
    end

    -- Elemental Shaman
    if specNumber == 262 then
        -- Move Maelstrom Bar
        local currentMaelstrom = UnitPower("player", Enum.PowerType.Maelstrom)
        local maxMaelstrom = UnitPowerMax("player", Enum.PowerType.Maelstrom)
        MovePrimaryBar(currentMaelstrom, maxMaelstrom)
        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\ShamanMaelstrom")
        primaryBar:SetStatusBarColor(1,1,1,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\TertiaryBar2")

        -- Move Mana Bar
        if AlternatePowerBar then
            SafeHide(AlternatePowerBar)
        end
        MoveTertiaryBar()

        barlayout = "Tertiary"
    end

    if class == "DEATHKNIGHT" then
        local currentRunicPower = UnitPower("player", Enum.PowerType.RunicPower)
        local maxRunicPower = UnitPowerMax("player", Enum.PowerType.RunicPower)

        -- Move Runic Power Bar
        MovePrimaryBar(currentRunicPower, maxRunicPower)

        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(0,0.82,1,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

        -- Check for Current and Max Runes
        if RuneFrame then
            RuneFrame:ClearAllPoints()
            RuneFrame:SetPoint("BOTTOM", primaryBar, "TOP", 2, 10)
        end

        comboPoints = RuneFrame
        barlayout = "PrimaryCombo"
    end

    -- Windwalker Monk
    if specNumber == 269 then
        local currentEnergy = UnitPower("player", Enum.PowerType.Energy)
        local maxEnergy = UnitPowerMax("player", Enum.PowerType.Energy)
        -- Move Energy Bar
        MovePrimaryBar(currentEnergy, maxEnergy)
        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(1,0.9,0.3,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")

        -- Check for Current and Max Chi
        if MonkHarmonyBarFrame then
            MonkHarmonyBarFrame:ClearAllPoints()
            MonkHarmonyBarFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 10)
        end

        comboPoints = MonkHarmonyBarFrame
        barlayout = "PrimaryCombo"
    end

    -- Brewmaster Monk
    if specNumber == 268 then
        local currentEnergy = UnitPower("player", Enum.PowerType.Energy)
        local maxEnergy = UnitPowerMax("player", Enum.PowerType.Energy)
        -- Move Energy Bar
        MovePrimaryBar(currentEnergy, maxEnergy)
        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(1,0.9,0.3,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\SecondaryBar2")
        -- Move Stagger Bar
        MoveSecondaryBar()

        barlayout = "Secondary"
    end

    if class == "EVOKER" then
        local currentMana = UnitPower("player", Enum.PowerType.Mana)
        local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)

        if specName == "Augmentation" then
            EvokerEbonMightBar:ClearAllPoints()

            -- Move Ebon Bar
            MovePrimaryBar(currentMana, maxMana)

            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            primaryBar:SetStatusBarColor(0.2,0.5,1,1)

            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\TertiaryBar2")

            MoveTertiaryBar()
            tertiaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\EvokerEbonMight")
            tertiaryBar:SetStatusBarColor(1,1,1,1)

            barlayout = "TertiaryCombo"
        else
            -- Move Mana Bar
            MovePrimaryBar(currentMana, maxMana)

            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            primaryBar:SetStatusBarColor(0.2,0.5,1,1)
            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
            uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

            barlayout = "PrimaryCombo"
        end

        -- Check for Current and Max Essence
        if EssencePlayerFrame then
            EssencePlayerFrame:ClearAllPoints()
            EssencePlayerFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 10)
        end

        comboPoints = EssencePlayerFrame
    end

    if specName == "Devourer" then
        local currentFury = UnitPower("player", Enum.PowerType.Fury)
        local maxFury = UnitPowerMax("player", Enum.PowerType.Fury)

        -- Move Fury Bar
        MovePrimaryBar(currentFury, maxFury)
        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\DemonHunterFury2")
        --primaryBar:SetStatusBarColor(0.8, 0.2, 0.8, 1)
        -- Move Devour Bar
        MoveSecondaryBar()

        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\SecondaryBar2")

        barlayout = "Secondary"
    end

    if class == "DRUID" then
        -- Check for current form
        local formID = GetShapeshiftFormID()
        local travelFormIDs = {
            3, 4, 27, 29
        }
        local boomkinIDs = {
            31, 32, 33, 34, 35
        }

        -- No Form
        if not formID then
            if specNumber == 102 then
                SafeHide(AlternatePowerBar)
                local currentAstral = UnitPower("player", Enum.PowerType.LunarPower)
                local maxAstral = UnitPowerMax("player", Enum.PowerType.LunarPower)
                -- Move Astral Bar
                MovePrimaryBar(currentAstral, maxAstral)
                primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\DruidStarPower2")
                primaryBar:SetStatusBarColor(1,1,1,1)
    
                -- Move Mana Bar
                MoveTertiaryBar()

                uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\TertiaryBar2")
                barlayout = "Tertiary"
            else
                local currentMana = UnitPower("player", Enum.PowerType.Mana)
                local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)
                -- Move Mana Bar
                MovePrimaryBar(currentMana, maxMana)
                primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
                primaryBar:SetStatusBarColor(0.2,0.5,1,1)
                uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
                uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)

                barlayout = "Primary"
            end
        end

        -- Travel Form
        if Contains(travelFormIDs, formID) or formID == 2 or formID == 36 then
            local currentMana = UnitPower("player", Enum.PowerType.Mana)
            local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)
            -- Move Mana Bar
            MovePrimaryBar(currentMana, maxMana)
            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            primaryBar:SetStatusBarColor(0.2,0.5,1,1)
            uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)
            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")

            barlayout = "Primary"
        end

        -- Cat Form
        if formID == 1 then
            local currentEnergy = UnitPower("player", Enum.PowerType.Energy)
            local maxEnergy = UnitPowerMax("player", Enum.PowerType.Energy)
            -- Move Energy Bar
            MovePrimaryBar(currentEnergy, maxEnergy)
            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            primaryBar:SetStatusBarColor(1,0.9,0.3,1)
            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\TertiaryBar2")

            -- Move Mana Bar
            MoveTertiaryBar()

            -- Check for Current and Max Combo Points
            if DruidComboPointBarFrame then
                DruidComboPointBarFrame:ClearAllPoints()
                DruidComboPointBarFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 10)
            end

            comboPoints = DruidComboPointBarFrame
            barlayout = "TertiaryCombo"
        end

        -- Bear Form
        if formID == 5 then
            local currentRage = UnitPower("player", Enum.PowerType.Rage)
            local maxRage = UnitPowerMax("player", Enum.PowerType.Rage)
            -- Move Rage Bar
            MovePrimaryBar(currentRage, maxRage)
            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            primaryBar:SetStatusBarColor(1,0.2,0.2,1)
            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\TertiaryBar2")

            -- Move Mana Bar
            MoveTertiaryBar()

            barlayout = "Tertiary"
        end

        if Contains(boomkinIDs, formID) then
            SafeHide(AlternatePowerBar)
            local currentAstral = UnitPower("player", Enum.PowerType.LunarPower)
            local maxAstral = UnitPowerMax("player", Enum.PowerType.LunarPower)
            -- Move Astral Bar
            MovePrimaryBar(currentAstral, maxAstral)
            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\DruidStarPower2")
            primaryBar:SetStatusBarColor(1,1,1,1)
    
            -- Move Mana Bar
            MoveTertiaryBar()

            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\TertiaryBar2")
            barlayout = "Tertiary"
        end
    end
end

local function UpdateAll()
    SetupPlayerFrame()
    CreateResourceBars()
    SetupTargetFrame()
    SetupTargetOfTargetFrame()
    SetupPetFrame()
    RepositionCooldownManager()
end

local function SafeUpdateAll()
    if InCombatLockdown() then
        pFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    UpdateAll()
end

local function SetTargetHealthBar()
    if UnitExists("target") then
        uiBorders.targetBorder:Hide()
        uiBorders.targetBg:Hide()
    else
        uiBorders.targetBorder:Show()
        uiBorders.targetBg:Show()
    end
end


pFrame:SetScript("OnEvent", function(self, event, unit)
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        SafeUpdateAll()
        CreateFrames()
        C_Timer.After(0.5, SetTargetHealthBar)
        C_Timer.After(0.5, SafeUpdateAll)
        C_Timer.After(1, SafeUpdateAll)
    elseif event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "UPDATE_SHAPESHIFT_FORM" then
        C_Timer.After(0.1, SafeUpdateAll)
    elseif event == "UI_SCALE_CHANGED" or event == "PLAYER_FLAGS_CHANGED" then
        C_Timer.After(0.2, SafeUpdateAll)
    elseif event == "PLAYER_REGEN_ENABLED" then
        UpdateAll()
        pFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
    elseif event == "EDIT_MODE_LAYOUTS_UPDATED" then
        C_Timer.After(0.1, SafeUpdateAll)
    elseif event == "UNIT_DISPLAYPOWER" or (event == "UNIT_MAXPOWER" and unit == "player") then
        SafeUpdateAll()
        --CreateResourceBars()
    elseif (event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT") and unit == "player" then
        UpdateAll()
        --CreateResourceBars()
    elseif event == "PLAYER_TARGET_CHANGED" then
        SetupTargetFrame()
        SetupTargetOfTargetFrame()
        SetTargetHealthBar()
    elseif event == "UNIT_TARGET" and unit == "target" then
        SetupTargetOfTargetFrame()
    elseif event == "UNIT_PET" then
        SetupPetFrame()
    elseif event == "PLAYER_TOTEM_UPDATE" then
        CreateResourceBars()
    end
end)

pFrame:HookScript("OnEvent", function(self, event, ...)
    if event == "EDIT_MODE_LAYOUTS_UPDATED" then
        PlayerFrame:ClearAllPoints()
        PlayerFrame:SetPoint("TOPRIGHT", primaryBar, "TOPLEFT", -CONFIG.powerBarPadding, 0)
        TargetFrame:ClearAllPoints()
        TargetFrame:SetPoint("TOPRIGHT", primaryBar, "TOPLEFT", CONFIG.powerBarPadding, 0)
    end
end)

    --[[elseif event == "UNIT_AURA" then
        UpdateAll()
        C_Timer.After(0.1, UpdateAll)]]

pFrame:RegisterEvent("PLAYER_LOGIN")
pFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
pFrame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
pFrame:RegisterEvent("UI_SCALE_CHANGED")
pFrame:RegisterEvent("PLAYER_FLAGS_CHANGED")
pFrame:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
pFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
pFrame:RegisterEvent("UNIT_AURA")
--pFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
pFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
pFrame:RegisterEvent("UNIT_DISPLAYPOWER")
pFrame:RegisterEvent("UNIT_MAXPOWER", "player")

pFrame:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
pFrame:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")

pFrame:RegisterEvent("UNIT_PET")
pFrame:RegisterEvent("UNIT_TARGET")
pFrame:RegisterEvent("PLAYER_TOTEM_UPDATE")


print("|cff9009bdPobertUI v0.1|r loaded.")