pfUI:RegisterSkin("Game Menu", "vanilla:tbc", function ()
  local function SkinGameMenuButton(button)
    if not button then return end

    SkinButton(button)

    local main = button.GetFontString and button:GetFontString()
    if main then
      main:SetTextColor(1,1,1,1)
      main:SetFont(pfUI.font_default, C.global.font_size, "OUTLINE")
      main:ClearAllPoints()
      main:SetPoint("CENTER", button, "CENTER", 0, 0)
    end
  end

  function pfUI:UpdateGameMenuLayout()
    local previous
    local top = -10
    local seen = {}
    local custom_top_buttons = {}

    local function AddTopButton(button)
      if button and not seen[button] then
        table.insert(custom_top_buttons, button)
        seen[button] = true
      end
    end

    local blizzard_buttons = {
      GameMenuButtonOptions,
      GameMenuButtonSoundOptions,
      GameMenuButtonUIOptions,
      GameMenuButtonKeybindings,
      GameMenuButtonMacros,
      GameMenuButtonRatings,
      GameMenuButtonLogout,
      GameMenuButtonQuit,
      GameMenuButtonContinue,
      GameMenuButtonHelp,
      GameMenuButtonCancel,
    }

    AddTopButton(_G.GameMenuButtonPFUI)
    AddTopButton(_G.GameMenuButtonPFUIAddOns)

    for _, child in pairs({ GameMenuFrame:GetChildren() }) do
      local name = child.GetName and child:GetName()
      local known

      if name and strfind(name, "^GameMenuButton") then
        for _, button in pairs(blizzard_buttons) do
          if child == button then
            known = true
            break
          end
        end

        if not known then
          AddTopButton(child)
        end
      end
    end

    for _, button in pairs(custom_top_buttons) do
      if button then
        button:ClearAllPoints()
        if previous then
          button:SetPoint("TOP", previous, "BOTTOM", 0, -2)
        else
          button:SetPoint("TOP", 0, top)
        end
        SkinGameMenuButton(button)
        previous = button
      end
    end

    if previous and _G.GameMenuButtonOptions then
      GameMenuButtonOptions:ClearAllPoints()
      GameMenuButtonOptions:SetPoint("TOP", previous, "BOTTOM", 0, -16)
    end
  end

  StripTextures(GameMenuFrame)
  CreateBackdrop(GameMenuFrame, nil, true, .75)
  CreateBackdropShadow(GameMenuFrame)

  GameMenuFrame:SetWidth(GameMenuFrame:GetWidth() - 30)
  if pfUI.expansion == 'tbc' then
    GameMenuFrame:SetHeight(GameMenuFrame:GetHeight() + 10)
  elseif pfUI.expansion == 'vanilla' then
    GameMenuFrame:SetHeight(GameMenuFrame:GetHeight() + 6)
  end

  local title = GetNoNameObject(GameMenuFrame, "FontString", "ARTWORK", MAIN_MENU)
  title:SetTextColor(1,1,1,1)
  title:ClearAllPoints()
  title:SetPoint("TOP", GameMenuFrame, "TOP", 0, 16)
  title:SetFont(pfUI.font_default, C.global.font_size + 2, "OUTLINE")

  local pfUIButton = CreateFrame("Button", "GameMenuButtonPFUI", GameMenuFrame, "GameMenuButtonTemplate")
  pfUIButton:SetText(T["|cff33ffccpf|cffffffffUI|cffcccccc Config"])
  pfUIButton:SetScript("OnClick", function()
    pfUI.gui:Show()
    HideUIPanel(GameMenuFrame)
  end)
  SkinGameMenuButton(pfUIButton)

  local buttons = {
    GameMenuButtonOptions,
    GameMenuButtonSoundOptions,
    GameMenuButtonUIOptions,
    GameMenuButtonKeybindings,
    GameMenuButtonMacros,
    GameMenuButtonRatings,
    GameMenuButtonLogout,
    GameMenuButtonQuit,
    GameMenuButtonContinue,
  }

  for _, button in pairs(buttons) do
    SkinGameMenuButton(button)
  end

  pfUI:UpdateGameMenuLayout()

  local updater = CreateFrame("Frame", nil, GameMenuFrame)
  updater:Hide()
  updater:SetScript("OnUpdate", function()
    if this.tick and this.tick > GetTime() then return end
    this.tick = GetTime() + .05
    this.count = (this.count or 0) + 1

    pfUI:UpdateGameMenuLayout()

    if this.count >= 3 then
      this.count = nil
      this.tick = nil
      this:Hide()
    end
  end)

  HookScript(GameMenuFrame, "OnShow", function()
    updater.count = nil
    updater.tick = nil
    updater:Show()
  end)
end)
