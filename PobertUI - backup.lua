-- PobertUI v0.1
local addonName = ...
local pFrame = CreateFrame("Frame")
local tFrame = CreateFrame("Frame")

local uiBorders = CreateFrame("Frame", "PUIFrame", PlayerFrame)
uiBorders:SetSize(256, 256)
uiBorders:SetFrameStrata("LOW")
uiBorders:SetFrameLevel(3)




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
    powerBarYOffset = -140,
    secondaryPowerWidth = 248,
    secondaryPowerHeight = 18,
    tertiaryPowerWidth = 200,
    tertiaryPowerHeight = 10,
}


-- General Functions
-- Safely hide elements by making them invisible and non-interactive
local function SafeHide(obj)
    if obj and obj.SetAlpha then
        obj:SetAlpha(0)
        -- Make it non-interactive but don't actually Hide() to prevent nil errors
        if obj.EnableMouse then
            obj:EnableMouse(false)
        end
        -- Store original Show so we can prevent it from appearing
        if obj.Show and not obj._originalShow then
            obj._originalShow = obj.Show
            obj.Show = function() end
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


-- Player Frame & Power Bars/Combo Points
local function SetupPlayerFrame()
    if not PlayerFrame or not PlayerFrame.PlayerFrameContainer then return end

    PlayerFrame:SetSize(CONFIG.playerWidth, CONFIG.playerHeight)

    -- Hide default player frame elements
    local function HidePlayerElements()
        FullHide(PlayerName)
        FullHide(PlayerLevelText)
        FullHide(PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual.PlayerPortraitCornerIcon)
        FullHide(PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture)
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
            healthBar:SetSize(CONFIG.playerWidth, CONFIG.playerHeight)
            healthBar:ClearAllPoints()
            healthBar:SetPoint("TOPLEFT", PlayerFrame, "TOPLEFT", 0, 0)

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
                attackIcon:SetPoint("CENTER", PlayerFrame, "BOTTOMLEFT", 0, 0)
            end   
            
            local leaderIcon = playerContextual.LeaderIcon
            if leaderIcon then
                leaderIcon:ClearAllPoints()
                leaderIcon:SetPoint("BOTTOMLEFT", PlayerFrame, "TOPLEFT", 0, 1)
            end

        end
        ExtraPlayerIcons()
    end
    SetupHealthBar()

    -- Create border texture
    if not uiBorders.playerBorder then
        uiBorders.playerBorder = uiBorders:CreateTexture(nil, "OVERLAY", nil, 1)
        uiBorders.playerBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\UnitFrame2")
        uiBorders.playerBorder:SetPoint("TOPRIGHT", PlayerFrame, "TOPRIGHT", 7, 8)
    end

end

local function SetupResourceBars()
    local specIndex = GetSpecialization()
    local specNumber, specName = nil, nil
    local _, class = UnitClass("player")
    local manaBar = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar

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

    local function MovePrimaryBar()
        if manaBar then
            manaBar:SetSize(CONFIG.powerBarWidth, CONFIG.powerBarHeight)
            manaBar:ClearAllPoints()
            manaBar:SetPoint("CENTER", UIParent, "CENTER", 0, CONFIG.powerBarYOffset)
        end
        if manaBar.ManaBarMask then
            manaBar.ManaBarMask:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            manaBar.ManaBarMask:SetSize(CONFIG.powerBarWidth, CONFIG.powerBarHeight)
            --manaBar.ManaBarMask:ClearAllPoints()
            --manaBar.ManaBarMask:SetPoint("CENTER", manaBar, "CENTER", 0, 0)
        end
        if manaBar.RightText then
            manaBar.RightText:SetFont(CONFIG.healthFont, CONFIG.healthFontSize, CONFIG.healthFontStyle)
            manaBar.RightText:ClearAllPoints()
            manaBar.RightText:SetPoint("CENTER", manaBar, "CENTER", 0, 0)
        end
        if manaBar.LeftText then
            manaBar.LeftText:SetFont(CONFIG.healthFont, CONFIG.hiddenTextSize, CONFIG.hiddenTextStyle)
            manaBar.LeftText:ClearAllPoints()
            manaBar.LeftText:SetPoint("LEFT", manaBar, "LEFT", 0, 0)
            manaBar.LeftText:SetTextColor(1, 1, 1, 0)
        end
        if manaBar.FullPowerFrame.SpikeFrame then
            SafeHide(manaBar.FullPowerFrame.SpikeFrame)
            SafeHide(manaBar.FullPowerFrame.PulseFrame)
        end

        if not manaBar.bg then
            manaBar.bg = manaBar:CreateTexture(nil, "BACKGROUND")
            manaBar.bg:SetPoint("TOPLEFT", manaBar, "TOPLEFT", -2.5, 0)
            manaBar.bg:SetPoint("BOTTOMRIGHT", manaBar, "BOTTOMRIGHT", 0, -1.5)
            manaBar.bg:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            manaBar.bg:SetVertexColor(0.3, 0.3, 0.3, 0.6)
        end

        if not uiBorders.resourceBorder then
            uiBorders.resourceBorder = uiBorders:CreateTexture(nil, "OVERLAY", nil, 5)
            uiBorders.resourceBorder:SetPoint("CENTER", manaBar, "CENTER", 0, 5)
        end
    end

    local function MoveSecondaryBar()
        if DemonHunterSoulFragmentsBar then
            local bar = DemonHunterSoulFragmentsBar
            bar:SetSize(CONFIG.secondaryPowerWidth, CONFIG.secondaryPowerHeight)
            bar:ClearAllPoints()
            bar:SetPoint("BOTTOM", manaBar, "TOP", 0, 2)
            
            if bar.PowerBarMask then
                FullHide(bar.PowerBarMask)
            end

            if bar.RightText then
                bar.RightText:SetFont(CONFIG.healthFont, CONFIG.secondaryFontSize, CONFIG.healthFontStyle)
                bar.RightText:ClearAllPoints()
                bar.RightText:SetPoint("CENTER", bar, "CENTER", 0, 0)
            end

            if bar.Ready then
                bar.Ready:SetSize(CONFIG.secondaryPowerWidth, CONFIG.secondaryPowerHeight)
            end

            if bar.Glow then
                bar.Glow:SetSize(CONFIG.secondaryPowerWidth, CONFIG.secondaryPowerHeight + 4)
            end

            if bar.Spark then
                bar.Spark:SetHeight(CONFIG.secondaryPowerHeight)
            end

            if bar.Deplete then
                bar.Deplete:SetSize(CONFIG.secondaryPowerWidth, CONFIG.secondaryPowerHeight)

            end

            if bar.CollapsingStarBackground then
                bar.CollapsingStarBackground:SetSize(CONFIG.secondaryPowerWidth, CONFIG.secondaryPowerHeight)
            end

            if bar.CollapsingStarDepleteFin then
                bar.CollapsingStarDepleteFin:SetSize(CONFIG.secondaryPowerWidth, CONFIG.secondaryPowerHeight)
            end


        end
    end

    local function MoveTertiaryBar()


    end

    local function SetupComboPoints()

    end

    local function DevourBarSetup()
        
    end


    --[[ All Specs with just 1 Resource Bar
    if Contains(oneBarSpecs, specNumber) then
        -- Move Mana/Rage/Focus/Fury Bars
        MovePrimaryBar()
        manaBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
    end]]

    if Contains(manaSpecs, specNumber) then
        -- Move Mana Bar
        local manaBarArea = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea


        MovePrimaryBar()
        manaBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        manaBar:SetStatusBarColor(0, 0.5, 1, 1)
        if manaBarArea.CostPredictionBar then
            manaBarArea.CostPredictionBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            manaBarArea.CostPredictionBar:SetStatusBarColor(0, 0.5, 1, 1)
        end
        if manaBarArea.ManaBarAnimatedLoss then
            manaBarArea.ManaBarAnimatedLoss:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            manaBarArea.ManaBarAnimatedLoss:SetStatusBarColor(0, 0.5, 1, 1)
        end


    end

    if Contains(rageSpecs, specNumber) then
        -- Move Rage Bar
        MovePrimaryBar()
        manaBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        manaBar:SetStatusBarColor(1, 0, 0, 1)
        if manaBar.FeedbackFrame then
            manaBar.FeedbackFrame.BarTexture:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            --manaBar.FeedbackFrame.BarTexture:SetSize(CONFIG.powerBarWidth, CONFIG.powerBarHeight)
            manaBar.FeedbackFrame.LossGlowTexture:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        end
    end

    if Contains(focusSpecs, specNumber) then
        -- Move Focus Bar
        MovePrimaryBar()
        manaBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        manaBar:SetStatusBarColor(1, 0.5, 0.25, 1)
    end

    if Contains(furySpecs, specNumber) then
        -- Move Fury Bar
        MovePrimaryBar()

        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\powerbar_v2.tga")

    end

    -- Arcane Mage
    if specNumber == 62 then
        -- Move Mana Bar

        -- Check Current and Max Arcane Charges

    end

    if class == "WARLOCK" then
        -- Move Mana Bar

        -- Check for Current and Max Soul Shards

    end

    if class == "ROGUE" then
        -- Move Energy Bar

        -- Check for Combo Points
    end

    if class == "PALADIN" then
        -- Move Mana Bar

        -- Check for Current and Max Holy Power

    end

    -- Shadow Priest
    if specNumber == 258 then
        -- Move Insanity Bar

        -- Move Mana Bar

    end

    -- Elemental Shaman
    if specNumber == 262 then
        -- Move Maelstrom Bar

        -- Move Mana Bar

    end

    if class == "DEATHKNIGHT" then
        -- Move Runic Power Bar

        -- Check for Current and Max Runes
    end

    -- Windwalker Monk
    if specNumber == 269 then
        -- Move Energy Bar

        -- Check for Current and Max Chi

    end

    -- Brewmaster Monk
    if specNumber == 268 then
        -- Move Energy Bar

        -- Move Stagger Bar

    end

    if class == "EVOKER" then
        -- Move Mana Bar

        -- Check for Current and Max Essence

    end

    if specName == "Devourer" then
        -- Move Fury Bar
        MovePrimaryBar()
        -- Move Devour Bar
        MoveSecondaryBar()
        
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\powerbar_devour.tga")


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
                -- Move Astral Bar
                -- Move Mana Bar
            else
                -- Move Mana Bar
            end
        end

        -- Travel Form
        if Contains(travelFormIDs, formID) then
            -- Move Mana Bar
        end

        -- Cat Form
        if formID == 1 then
            -- Move Energy Bar
            -- Move Mana Bar
            -- Check for Current and Max Combo Points
        end

        -- Bear Form
        if formID == 5 then
            -- Move Rage Bar
            -- Move Mana Bar
        end

        if Contains(boomkinIDs, formID) then
            -- Move Astral Bar
            -- Move Mana Bar
        end


    end
    
end


local primaryBar
local secondaryBar
local tertiaryBar
local comboPoints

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

        --[[
        if DemonHunterSoulFragmentsBar then
            local bar = DemonHunterSoulFragmentsBar
            SafeHide(bar)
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
        end]]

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

            uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, -6)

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


    --[[ All Specs with just 1 Resource Bar
    if Contains(oneBarSpecs, specNumber) then
        -- Move Mana/Rage/Focus/Fury Bars
        MovePrimaryBar()
        manaBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
    end]]

    if Contains(manaSpecs, specNumber) then
        local currentMana = UnitPower("player", Enum.PowerType.Mana)
        local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)

        -- Move Mana Bar
        MovePrimaryBar(currentMana, maxMana)

        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        primaryBar:SetStatusBarColor(0.2,0.5,1,1)
        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
        uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)


    end

    if Contains(rageSpecs, specNumber) then
        -- Move Rage Bar
        MovePrimaryBar()
        --manaBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        --manaBar:SetStatusBarColor(1, 0, 0, 1)
        --if manaBar.FeedbackFrame then
        --    manaBar.FeedbackFrame.BarTexture:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            --manaBar.FeedbackFrame.BarTexture:SetSize(CONFIG.powerBarWidth, CONFIG.powerBarHeight)
        --    manaBar.FeedbackFrame.LossGlowTexture:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        --end
    end

    if Contains(focusSpecs, specNumber) then
        -- Move Focus Bar
        MovePrimaryBar()
        --manaBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
        --manaBar:SetStatusBarColor(1, 0.5, 0.25, 1)
    end

    if Contains(furySpecs, specNumber) then
        local currentFury = UnitPower("player", Enum.PowerType.Fury)
        local maxFury = UnitPowerMax("player", Enum.PowerType.Fury)
        -- Move Fury Bar
        MovePrimaryBar(currentFury, maxFury)
        primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\DemonHunterFury2")

        uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar")

    end

    -- Arcane Mage
    if specNumber == 62 then
        -- Move Mana Bar

        -- Check Current and Max Arcane Charges

    end

    if class == "WARLOCK" then
        -- Move Mana Bar

        -- Check for Current and Max Soul Shards

    end

    if class == "ROGUE" then
        -- Move Energy Bar

        -- Check for Combo Points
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
        PaladinPowerBarFrame:ClearAllPoints()
        PaladinPowerBarFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 5)

    end

    -- Shadow Priest
    if specNumber == 258 then
        -- Move Insanity Bar

        -- Move Mana Bar

    end

    -- Elemental Shaman
    if specNumber == 262 then
        -- Move Maelstrom Bar

        -- Move Mana Bar

    end

    if class == "DEATHKNIGHT" then
        -- Move Runic Power Bar

        -- Check for Current and Max Runes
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
        MonkHarmonyBarFrame:ClearAllPoints()
        MonkHarmonyBarFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 10)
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


    end

    if class == "EVOKER" then
        local currentMana = UnitPower("player", Enum.PowerType.Mana)
        local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)

        if specName == "Augmentation" then
            SafeHide(EvokerEbonMightBar)

            -- Move Ebon Bar
            MovePrimaryBar(currentMana, maxMana)

            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            primaryBar:SetStatusBarColor(0.2,0.5,1,1)

            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\TertiaryBar2")

            MoveTertiaryBar()
            tertiaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\statusbars\\EvokerEbonMight")
            tertiaryBar:SetStatusBarColor(1,1,1,1)
        else
            -- Move Mana Bar
            MovePrimaryBar(currentMana, maxMana)

            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            primaryBar:SetStatusBarColor(0.2,0.5,1,1)
            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
            uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)
        end

        -- Check for Current and Max Essence
        EssencePlayerFrame:ClearAllPoints()
        EssencePlayerFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 10)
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
            else
                local currentMana = UnitPower("player", Enum.PowerType.Mana)
                local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)
                -- Move Mana Bar
                MovePrimaryBar(currentMana, maxMana)
                primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
                primaryBar:SetStatusBarColor(0.2,0.5,1,1)
                uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
                uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)
            end
        end

        -- Travel Form
        if Contains(travelFormIDs, formID) then
            local currentMana = UnitPower("player", Enum.PowerType.Mana)
            local maxMana = UnitPowerMax("player", Enum.PowerType.Mana)
            -- Move Mana Bar
            MovePrimaryBar(currentMana, maxMana)
            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            primaryBar:SetStatusBarColor(0.2,0.5,1,1)
            uiBorders.resourceBorder:SetPoint("CENTER", primaryBar, "CENTER", -0.5, 4)
            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\PrimaryBar2")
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
            DruidComboPointBarFrame:ClearAllPoints()
            DruidComboPointBarFrame:SetPoint("BOTTOM", primaryBar, "TOP", 0, 10)
        end

        -- Bear Form
        if formID == 5 then
            local currentRage = UnitPower("player", Enum.PowerType.Rage)
            local maxRage = UnitPowerMax("player", Enum.PowerType.Rage)
            -- Move Rage Bar
            MovePrimaryBar(currentRage, maxRage)
            primaryBar:SetStatusBarTexture("Interface\\AddOns\\PobertUI\\Images\\PUF_BarTexture")
            primaryBar:SetStatusBarColor(1,0.1,0.1,1)
            uiBorders.resourceBorder:SetTexture("Interface\\AddOns\\PobertUI\\Images\\TertiaryBar2")

            -- Move Mana Bar
            MoveTertiaryBar()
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
        end


    end
    
end

local function UpdateAll()
    SetupPlayerFrame()
    CreateResourceBars()
end

pFrame:SetScript("OnEvent", function(self, event, unit)
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        --[[local portrait = _G["PlayerFramePortrait"]
        if portrait then
            portrait:Hide()
        end]]
        UpdateAll()
        C_Timer.After(0.5, UpdateAll)
    elseif event == "ACTIVE_TALENT_GROUP_CHANGED" then
        C_Timer.After(0.1, UpdateAll)
    elseif event == "UI_SCALE_CHANGED" or event == "PLAYER_FLAGS_CHANGED" then
        C_Timer.After(0.2, UpdateAll)
    --[[elseif event == "EDIT_MODE_LAYOUTS_UPDATED" then
        C_Timer.After(0.1, UpdateAll)]]
    elseif event == "UNIT_AURA" then
        UpdateAll()
        C_Timer.After(0.1, UpdateAll)
    elseif (event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT") and unit == "player" then
        CreateResourceBars()
    --elseif event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_SUCCEEDED" then
    --    C_Timer.After(0, CreateResourceBars)
    end

end)

pFrame:RegisterEvent("PLAYER_LOGIN")
pFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
pFrame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
pFrame:RegisterEvent("UI_SCALE_CHANGED")
pFrame:RegisterEvent("PLAYER_FLAGS_CHANGED")
pFrame:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
pFrame:RegisterEvent("UNIT_AURA")

pFrame:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
pFrame:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")
pFrame:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
pFrame:RegisterUnitEvent("UNIT_SPELLCAST_STOP", "player")
pFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")



print("|cff9009bdPobertUI v0.1|r loaded.")