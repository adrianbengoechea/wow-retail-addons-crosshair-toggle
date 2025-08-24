-- ---------
-- CROSSHAIR KEY BINDINGS NAMES
-- ---------

-- BINDING_HEADER_CROSSHAIR_TOGGLE = "Crosshair"
-- BINDING_NAME_TOGGLE_CROSSHAIR   = "Toggle Crosshair"

-- ---------
-- CROSSHAIR DATABASE
-- ---------

CrosshairDB = CrosshairDB or {

  active = false,
  size = 25, 
  alpha = 0.8, 

  menuToggled = false,
  menuToggledChat = false,

  openedDialog = false,
  -- EnableMouselookSync = true,

}

-- ---------
-- CROSSHAIR FRAME
-- ---------

local crosshair = CreateFrame("Frame", "CrosshairFrame", UIParent)

crosshair:SetPoint("CENTER")
crosshair:SetFrameStrata("TOOLTIP")
crosshair:SetSize(CrosshairDB.size, CrosshairDB.size)

-- ---------
-- CROSSHAIR TEXTURE
-- ---------

local crosshairTexture = crosshair:CreateTexture(nil, "OVERLAY")
crosshairTexture:SetAllPoints(true)
crosshairTexture:SetTexture("Interface\\CURSOR\\Crosshairs")
crosshairTexture:SetAlpha(CrosshairDB.alpha or 1.0)


-- ---------
-- CROSSHAIR DISABLE ON LOAD
-- ---------

crosshair:Hide()



-- ---------
-- MESSAGES FUNCTIONS
-- ---------

local function log(msg) 
  print("|cffffd200Crosshair:|r "..tostring(msg)) 
end

-- ---------
-- CROSSHAIR HANDLE FUNCTIONS
-- ---------
function CrosshairHandle_Hide()
  crosshair:Hide()
  CrosshairDB.active = false
end

function CrosshairHandle_Show()
  crosshair:Show() 
  CrosshairDB.active = true
end

function CrosshairHandle_Toggle()

  isShown = crosshair:IsShown()

  if isShown then 
    CrosshairHandle_Hide()
  else 
    CrosshairHandle_Show()
  end

end

local function CrosshairHandle_UpdateSize(px)
  px = tonumber(px)

  if not px then return end

  if px < 8 then px = 8 elseif px > 256 then px = 256 end

  CrosshairDB.size = px

  crosshair:SetSize(px, px)
  log(("size %d px"):format(px))
end

local function CrosshairHandle_UpdateAlpha(a)
  a = tonumber(a)
  if not a then return end
  if a < 0 then a = 0 elseif a > 1 then a = 1 end
  CrosshairDB.alpha = a
  crosshairTexture:SetAlpha(a)
  log(("alpha %.2f"):format(a))
end

-- local function NeedsCursor()
--   return (GameMenuFrame and GameMenuFrame:IsShown())
--       or (SettingsPanel and SettingsPanel:IsShown())         -- Retail settings
--       or (StaticPopup1 and StaticPopup1:IsShown())
--       or (SpellBookFrame and SpellBookFrame:IsShown())
--       or (FriendsFrame and FriendsFrame:IsShown())
-- end
 

-- ---------
-- CROSSHAIR COMMANDS
-- ---------

SLASH_CROSSHAIR1 = "/crosshair"
SlashCmdList.CROSSHAIR = function(msg)

  msg = (msg or ""):lower()

  local cmd, arg = msg:match("^(%S+)%s*(.*)$")

  if cmd == "toggle" then
    CrosshairHandle_Toggle()

  elseif cmd == "size" and arg ~= "" then
    CrosshairHandle_UpdateSize(arg)

  elseif cmd == "opacity" and arg ~= "" then
    CrosshairHandle_UpdateAlpha(arg)

  else
    print("|cffffd200Crosshair commands:|r")
    print("  /crosshair toggle         - show/hide")
    print("  /crosshair size <px>      - size (8–256)")
    print("  /crosshair opacity <0–1>    - opacity")
    
  end

end


-- log(CrosshairDB.active)
-- log(CrosshairDB.size)
-- log(CrosshairDB.alpha)
-- log(CrosshairDB.alpha)

-- CrosshairHandle_Toggle()


-- local function SyncWithMouselook()
--   local mlook   = IsMouselooking()
--   local escOpen = GameMenuFrame and GameMenuFrame:IsShown() or false
  
--   -- if escOpen and mlook then
--   --   hardUnlockMouselook()
--   -- end

--   -- Crosshair visibility follows "mouselook AND not in menu"
--   local shouldShowCrosshair = mlook and not escOpen

--   if shouldShowCrosshair then
--     if not crosshair:IsShown() then crosshair:Show() end
--   else
--     if crosshair:IsShown() then crosshair:Hide() end
--   end
-- end



-- local ticker
-- local function StartTicker()
--   if ticker then return end
--   ticker = C_Timer.NewTicker(0.10, SyncWithMouselook)
-- end


-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------



-- =====================================
-- Keybinding names (what you see in UI)
-- =====================================
-- BINDING_HEADER_HOLDTOLOOK    = "Hold To Look"
BINDING_NAME_HOLDTOLOOK_TOGGLE = "Toggle Mouselook (lock camera)"
BINDING_NAME_HOLDTOLOOK_STOP   = "Stop Mouselook"

-- ==================
-- SavedVariables (if you want later)
-- ==================
HoldToLookDB = HoldToLookDB or {
  autoReleaseOnChat = true,   -- stop when chat edit box opens
  autoReleaseOnMenu = true,   -- stop when GameMenu shows
}

-- ==========
-- Utilities
-- ==========
local function IsChatEditing()
  if not HoldToLookDB.autoReleaseOnChat then return false end
  local editBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() or nil
  return editBox and editBox:IsShown()
end

local function IsGameMenuOpen()
  if not HoldToLookDB.autoReleaseOnMenu then return false end
  return GameMenuFrame and GameMenuFrame:IsShown()
end


-- Enable Action Cam and set over-shoulder offset
local function EnableActionCam()
  -- "basic" is usually enough; "full" is more aggressive
  ConsoleExec("ActionCam basic")
end

local function SetShoulderOffset(x)
  -- Positive = usually right, negative = left (flip if it feels reversed for your model)
  SetCVar("test_cameraOverShoulder", x)
end



local function NormalizeCameraOnLock()
  -- Trick: call SetView twice to force an immediate snap to the saved view
  SetView(5)
  C_Timer.After(0, function() SetView(5) end)
end

-- ==========
-- Core API
-- ==========

local function ApplyCameraOffset()
  SetCVar("cameraTargetFocusOffsetX", 0.5) -- right
  SetCVar("cameraTargetFocusOffsetY", 0)   -- no forward/back
  SetCVar("cameraTargetFocusOffsetZ", 0)   -- no vertical
end

local function ResetCameraOffset()
  SetCVar("cameraTargetFocusOffsetX", 0)
  SetCVar("cameraTargetFocusOffsetY", 0)
  SetCVar("cameraTargetFocusOffsetZ", 0)
end

function HoldToLook_Start()
  if not IsMouselooking() and not IsChatEditing() and not IsGameMenuOpen() then

    EnableActionCam()
    SetShoulderOffset(0.5)

    CrosshairHandle_Show()
    -- ApplyCameraOffset()

    MouselookStart()

  end
end

function HoldToLook_Stop()
  if IsMouselooking() then
    SetCVar("test_cameraOverShoulder", 0)
    CrosshairHandle_Hide()
    MouselookStop()
    -- ResetCameraOffset()
  end
end

function HoldToLook_Toggle()
  if IsMouselooking() then

    HoldToLook_Stop()

  else
    
    HoldToLook_Start()
    
  end
end

-- =====================
-- Event / UI Hooks
-- =====================
-- local f = CreateFrame("Frame")
-- f:RegisterEvent("PLAYER_LOGIN")
-- f:SetScript("OnEvent", function()
--   -- Stop when Game Menu (ESC) opens
--   if GameMenuFrame then
--     GameMenuFrame:HookScript("OnShow", function()
--       HoldToLook_Stop()
--     end)
--   end

--   -- Also stop when a chat edit box is focused
--   -- (this keeps you from typing while locked)
--   local watcher = CreateFrame("Frame")
--   watcher:SetScript("OnUpdate", function()
--     -- lightweight check; runs only when client is rendering
--     if IsMouselooking() and (IsChatEditing() or IsGameMenuOpen()) then
--       HoldToLook_Stop()
--     end
--   end)
-- end)

-- =====================
-- Slash commands
-- =====================
SLASH_LOOKLOCK1 = "/looklock"
SlashCmdList["LOOKLOCK"] = function(msg)
  msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if msg == "on" then
    HoldToLook_Start()
    print("|cff33ff99HoldToLook|r: mouselook ON")
  elseif msg == "off" then
    HoldToLook_Stop()
    print("|cff33ff99HoldToLook|r: mouselook OFF")
  elseif msg == "toggle" or msg == "" then
    HoldToLook_Toggle()
  elseif msg == "help" then
    print("|cff33ff99HoldToLook|r commands: /looklock on | off | toggle")
  else
    print("|cff33ff99HoldToLook|r: unknown arg. Try /looklock help")
  end
end


local f = CreateFrame("Frame")

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_LOGIN")

f:SetScript("OnEvent", function(self, event, ...)


  if event == "PLAYER_LOGIN" then 

    -- log("player login")


    log(" --- ")
    log(CrosshairDB.menuToggled)

    


    


    -- Stop when Game Menu (ESC) opens
    if GameMenuFrame then

      GameMenuFrame:HookScript("OnShow", function()

        isShown = crosshair:IsShown()

        if isShown then

          HoldToLook_Stop()

          CrosshairDB.menuToggled = true

        end

      end)

      GameMenuFrame:HookScript("OnHide", function()

        if CrosshairDB.menuToggled == true then
        
          HoldToLook_Start()

          CrosshairDB.menuToggled = false
        
        end

      end)

    end

    -- Also stop when a chat edit box is focused
    -- (this keeps you from typing while locked)
    local watcher = CreateFrame("Frame")
    watcher:SetScript("OnUpdate", function()

      -- log("frame interaction OnUpdate")

      if IsMouselooking() and (IsChatEditing() or IsGameMenuOpen()) then

        isShown = crosshair:IsShown()

        if isShown then

          HoldToLook_Stop()

          CrosshairDB.menuToggledChat = true

        end

      end

      if CrosshairDB.menuToggledChat == true and not (IsChatEditing() or IsGameMenuOpen()) then

        HoldToLook_Start()

        CrosshairDB.menuToggledChat = false
      
      end
      

      



    end)
    

  end
  
  
end)