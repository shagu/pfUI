pfUI:RegisterModule("energytick", "vanilla:tbc", function ()
  if not pfUI.uf or not pfUI.uf.player then return end

  local energytick = CreateFrame("Frame", nil, pfUI.uf.player.power.bar)
  energytick:SetAllPoints(pfUI.uf.player.power.bar)
  energytick:RegisterEvent("PLAYER_ENTERING_WORLD")
  energytick:RegisterEvent("UNIT_DISPLAYPOWER")
  energytick:RegisterEvent("UNIT_ENERGY")
  energytick:RegisterEvent("UNIT_MANA")
  pcall(energytick.RegisterEvent, energytick, "UNIT_POWER")
  pcall(energytick.RegisterEvent, energytick, "UNIT_POWER_UPDATE")
  pcall(energytick.RegisterEvent, energytick, "UNIT_POWER_FREQUENT")

  local power_events = {
    UNIT_MANA = true,
    UNIT_ENERGY = true,
    UNIT_POWER = true,
    UNIT_POWER_UPDATE = true,
    UNIT_POWER_FREQUENT = true,
  }

  local function GetPlayerPowerMode()
    local id, token = UnitPowerType("player")
    local power = token or id

    if power then
      power = string.upper(tostring(power))
    end

    if id == 0 or power == "MANA" then
      return "MANA"
    elseif id == 3 or power == "ENERGY" then
      return "ENERGY"
    end
  end

  local function GetPlayerPower()
    if UnitPower then
      local power = UnitPower("player")
      if power then return power end
    end

    return UnitMana("player")
  end

  local function GetPlayerPowerMax()
    if UnitPowerMax then
      local power = UnitPowerMax("player")
      if power then return power end
    end

    return UnitManaMax("player")
  end

  local function UpdateMode()
    local mode = GetPlayerPowerMode()

    if mode == "MANA" and C.unitframes.player.manatick == "1" then
      energytick.mode = "MANA"
      energytick.spark:Show()
    elseif mode == "ENERGY" and C.unitframes.player.energy == "1" then
      energytick.mode = "ENERGY"
      energytick.spark:Show()
    else
      energytick.mode = nil
      energytick.spark:Hide()
    end
  end

  local function UpdateTick()
    if not energytick.mode then return end

    energytick.currentMana = GetPlayerPower()
    if energytick.currentMana then
      local diff = 0
      if energytick.lastMana then
        diff = energytick.currentMana - energytick.lastMana
      end

      if energytick.mode == "MANA" and diff < 0 then
        energytick.target = 5
      elseif energytick.mode == "MANA" and diff > 0 then
        if energytick.max ~= 5 and diff > (energytick.badtick and energytick.badtick*1.2 or 5) then
          energytick.target = 2
        else
          energytick.badtick = diff
        end
      elseif energytick.mode == "ENERGY" and diff > 0 then
        energytick.target = 2
      end

      if diff ~= 0 or not energytick.lastMana then
        energytick.lastMana = energytick.currentMana
      end
    end
  end

  energytick:SetScript("OnEvent", function()
    UpdateMode()

    if event == "PLAYER_ENTERING_WORLD" or event == "UNIT_DISPLAYPOWER" then
      this.lastMana = GetPlayerPower()
      this.start, this.max, this.current, this.target = nil, nil, nil, nil
    elseif power_events[event] and (not arg1 or arg1 == "player") then
      UpdateTick()
    end
  end)

  energytick:SetScript("OnUpdate", function()
    if (this.modeTick or 0) < GetTime() then
      UpdateMode()
      this.modeTick = GetTime() + .25
    end

    UpdateTick()

    if not this.start and this.mode == "ENERGY" then
      this.target = 2
    elseif not this.start and this.mode == "MANA" then
      local power, powermax = GetPlayerPower(), GetPlayerPowerMax()
      if power and powermax and power < powermax then
        this.target = 5
      end
    end

    if this.target then
      this.start, this.max = GetTime(), this.target
      this.target = nil
    end

    if not this.start then return end

    this.current = GetTime() - this.start

    if this.current > this.max then
      this.start, this.max, this.current = GetTime(), 2, 0
    end

    if not C.unitframes.player.pheight then return end

    local width = pfUI.uf.player.power.bar:GetWidth()
    if not width or width == 0 then
      width = C.unitframes.player.pwidth ~= "-1" and C.unitframes.player.pwidth or C.unitframes.player.width
    end

    local pos = width * (this.current / this.max)
    this.spark:ClearAllPoints()
    this.spark:SetPoint("LEFT", pos - 1, 0)
  end)

  energytick.spark = CreateFrame("Frame", nil, energytick)
  energytick.spark:SetHeight(C.unitframes.player.pheight + 15)
  energytick.spark:SetWidth(2)
  energytick.spark:SetFrameLevel(pfUI.uf.player.power.bar:GetFrameLevel() + 8)
  energytick.spark.tex = energytick.spark:CreateTexture(nil, "OVERLAY")
  energytick.spark.tex:SetAllPoints(energytick.spark)
  energytick.spark.tex:SetTexture("Interface\\BUTTONS\\WHITE8X8")
  energytick.spark.tex:SetVertexColor(1, 1, 1, .85)
  energytick.spark:Hide()

  -- update spark size on player frame changes
  local hookUpdateConfig = pfUI.uf.player.UpdateConfig
  function pfUI.uf.player.UpdateConfig()
    -- update spark sizes
    energytick.spark:SetHeight(C.unitframes.player.pheight + 15)
    energytick.spark:SetWidth(2)

    -- run default unitframe update function
    hookUpdateConfig(pfUI.uf.player)
  end
end)
