-- ============================================================================
-- Atlas BSS :: features/planters.lua
-- Planter & nectar data tables, timer parser, growth checker & auto planter scheduler
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

local M = {}

function M.initData(Atlas)
  local _RT = Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local v6, v8, v9, v10, v11, v14
  Atlas.State.PlanterData = {
    comforting = { "Pine Tree Forest", "Bamboo Field", "Dandelion Field" },
    invigorating = { "Pepper Patch", "Mountain Top Field", "Cactus Field", "Clover Field" },
    refreshing = { "Coconut Field", "Strawberry Field", "Blue Flower Field" },
    satisfying = { "Pumpkin Patch", "Pineapple Patch", "Sunflower Field" },
    motivating = { "Rose Field", "Spider Field", "Stump Field", "Mushroom Field" },
    planters = {
      PlasticPlanter = {
        DisplayName = "Plastic Planter",
        GrowthFields = {},
        NectarTypes = {
          satisfying = 1,
          comforting = 1,
          invigorating = 1,
          refreshing = 1,
          motivating = 1,
        },
      },
      TicketPlanter = {
        DisplayName = "Ticket Planter",
        GrowthFields = {},
        NectarTypes = {
          satisfying = 2,
          comforting = 2,
          invigorating = 2,
          refreshing = 2,
          motivating = 2,
        },
      },
      StickerPlanter = {
        DisplayName = "Sticker Planter",
        GrowthFields = {},
        NectarTypes = {
          satisfying = 2,
          comforting = 2,
          invigorating = 2,
          refreshing = 2,
          motivating = 2,
        },
      },
      FestivePlanter = {
        DisplayName = "Festive Planter",
        GrowthFields = {},
        NectarTypes = {
          satisfying = 3,
          comforting = 3,
          invigorating = 3,
          refreshing = 3,
          motivating = 3,
        },
      },
      CandyPlanter = {
        DisplayName = "Candy Planter",
        GrowthFields = { ["Coconut Field"] = 1.25, ["Strawberry Field"] = 1.25, ["Pineapple Patch"] = 1.25 },
        NectarTypes = { motivating = 1.2 },
      },
      ["Red ClayPlanter"] = {
        DisplayName = "Red Clay Planter",
        GrowthFields = { ["Pepper Patch"] = 1.25, ["Rose Field"] = 1.25, ["Strawberry Field"] = 1.25, ["Mushroom Field"] = 1.25 },
        NectarTypes = { invigorating = 1.2, satisfying = 1.2 },
      },
      ["Blue ClayPlanter"] = {
        DisplayName = "Blue Clay Planter",
        GrowthFields = { ["Blue Flower Field"] = 1.25, ["Pine Tree Forest"] = 1.25, ["Stump Field"] = 1.25, ["Bamboo Field"] = 1.25 },
        NectarTypes = { refreshing = 1.2, comforting = 1.2 },
      },
      TackyPlanter = {
        DisplayName = "Tacky Planter",
        GrowthFields = {
          ["Sunflower Field"] = 1.25,
          ["Mushroom Field"] = 1.25,
          ["Dandelion Field"] = 1.25,
          ["Clover Field"] = 1.25,
          ["Blue Flower Field"] = 1.25,
        },
        NectarTypes = { satisfying = 1.25, comforting = 1.25 },
      },
      PesticidePlanter = {
        DisplayName = "Pesticide Planter",
        GrowthFields = { ["Strawberry Field"] = 1.3, ["Spider Field"] = 1.3, ["Bamboo Field"] = 1.3 },
        NectarTypes = { motivating = 1.3, satisfying = 1.3 },
      },
      HydroponicPlanter = {
        DisplayName = "Hydroponic Planter",
        GrowthFields = { ["Blue Flower Field"] = 1.5, ["Pine Tree Forest"] = 1.5, ["Stump Field"] = 1.5, ["Bamboo Field"] = 1.5 },
        NectarTypes = { refreshing = 1.4, comforting = 1.4 },
      },
      ["Heat-TreatedPlanter"] = {
        DisplayName = "Heat-Treated Planter",
        GrowthFields = { ["Pepper Patch"] = 1.5, ["Rose Field"] = 1.5, ["Strawberry Field"] = 1.5, ["Mushroom Field"] = 1.5 },
        NectarTypes = { invigorating = 1.4, motivating = 1.4 },
      },
      PetalPlanter = {
        DisplayName = "Petal Planter",
        GrowthFields = {
          ["Sunflower Field"] = 1.5,
          ["Dandelion Field"] = 1.5,
          ["Spider Field"] = 1.5,
          ["Pineapple Patch"] = 1.5,
          ["Coconut Field"] = 1.5,
        },
        NectarTypes = { satisfying = 1.5, comforting = 1.5 },
      },
      PlentyPlanter = {
        DisplayName = "The Planter Of Plenty",
        GrowthFields = { ["Mountain Top Field"] = 1.5, ["Coconut Field"] = 1.5, ["Pepper Patch"] = 1.5, ["Stump Field"] = 1.5 },
        NectarTypes = {
          satisfying = 1.5,
          comforting = 1.5,
          invigorating = 1.5,
          refreshing = 1.5,
          motivating = 1.5,
        },
      },
    },
  }
  v14 = {}
  v10 = {}
  v6 = v10
  v6[1] = {
    Name = "CandyPlanter",
    DisplayName = "Candy Planter",
    Fields = { "Blue Flower Field", "Strawberry Field", "Pineapple Patch" },
  }
  v6[2] = { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" }
  v6[3] = {
    Fields = { "Stump Field" },
  }
  v14.Gumdrops = v10
  v11 = {}
  v6 = v11
  v6[1] = {
    Fields = { "Blue Flower Field", "Bamboo Field", "Stump Field", "Pine Tree Forest" },
  }
  v14.Blueberry = v11
  v11 = {}
  v6 = v11
  v6[1] = {
    Fields = { "Mushroom Field", "Strawberry Field", "Rose Field", "Pepper Patch" },
  }
  v14.Strawberry = v11
  v8 = {}
  v6 = v8
  v6[1] = {
    Fields = { "Pineapple Patch" },
  }
  v14.Pineapple = v8
  v9 = {}
  v6 = v9
  v6[1] = { Name = "TackyPlanter", DisplayName = "Tacky Planter" }
  v6[2] = {
    Fields = { "Sunflower Field" },
  }
  v14.SunflowerSeed = v9
  v10 = {}
  v6 = v10
  v6[1] = { Name = "Blue ClayPlanter", DisplayName = "Blue Clay Planter" }
  v6[2] = {
    Fields = { "Sunflower Field", "Blue Flower Field", "Rose Field" },
  }
  v14.Honeysuckle = v10
  v9 = {}
  v6 = v9
  v6[1] = {
    Name = "Heat-TreatedPlanter",
    DisplayName = "Heat-Treated Planter",
    Fields = { "Cactus Field" },
  }
  v6[2] = {
    Fields = { "Cactus Field", "Rose Field" },
  }
  v14.Stinger = v9
  v8 = {}
  v6 = v8
  v6[1] = {
    Fields = { "Pine Tree Forest" },
  }
  v14.Whirligig = v8
  v9 = {}
  v6 = v9
  v6[1] = { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" }
  v6[2] = {
    Name = "Blue ClayPlanter",
    DisplayName = "Blue Clay Planter",
    Fields = { "Spider Field" },
  }
  v14["Micro-Converter"] = v9
  v14.JellyBeans = {
    { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
    { Name = "PetalPlanter", DisplayName = "Petal Planter" },
    { Name = "CandyPlanter", DisplayName = "Candy Planter" },
  }
  v14.BlueExtract = {
    { Name = "HydroponicPlanter", DisplayName = "Hydroponic Planter" },
  }
  v14.RedExtract = {
    { Name = "Heat-TreatedPlanter", DisplayName = "Heat-Treated Planter" },
    { Name = "Red ClayPlanter", DisplayName = "Red Clay Planter" },
  }
  v8 = {}
  v6 = v8
  v6[1] = {
    Name = "CandyPlanter",
    DisplayName = "Candy Planter",
    Fields = { "Stump Field" },
  }
  v14.Glue = v8
  v10 = {}
  v6 = v10
  v6[1] = {
    Name = "HydroponicPlanter",
    DisplayName = "Hydroponic Planter",
    Fields = { "Sunflower Field" },
  }
  v6[2] = { Name = "HydroponicPlanter", DisplayName = "Hydroponic Planter" }
  v6[3] = {
    Fields = { "Sunflower Field" },
  }
  v14.Oil = v10
  v10 = {}
  v6 = v10
  v6[1] = {
    Name = "Heat-TreatedPlanter",
    DisplayName = "Heat-Treated Planter",
    Fields = { "Pineapple Patch" },
  }
  v6[2] = { Name = "Heat-TreatedPlanter", DisplayName = "Heat-Treated Planter" }
  v6[3] = {
    Fields = { "Pineapple Patch" },
  }
  v14.Enzymes = v10
  v14.Neonberry = {
    { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
    { Name = "PesticidePlanter", DisplayName = "Pesticide Planter" },
  }
  Atlas.State.PlanterData.items = v14
  Atlas.State.PlanterData.itemsquest = function(p1, p2, p3)
    local v2
    local _pc = 275
    while _pc do
      if _pc <= 169 then
        if _pc <= 107 then
          if _pc <= 51 then
            if _pc <= 26 then
              if _pc <= 10 then
                if _pc <= 3 then
                  if _pc <= 1 then
                    v2 = p1 == "PlentyPlanter"
                    if v2 then
                      _pc = 32
                    else
                      _pc = 51
                    end
                  else
                    v2 = p2 == "Blue Flower Field"
                    if v2 then
                      _pc = 32
                    else
                      _pc = 33
                    end
                  end
                else
                  if p3 ~= "Strawberry" then
                    _pc = 90
                  else
                    _pc = 24
                  end
                end
              else
                if _pc <= 24 then
                  v2 = p2 == "Mushroom Field"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 77
                  end
                else
                  v2 = p2 == "Stump Field"
                  _pc = 290
                end
              end
            else
              if _pc <= 35 then
                if _pc <= 33 then
                  if _pc <= 32 then
                    return v2
                  else
                    v2 = p2 == "Bamboo Field"
                    _pc = 280
                  end
                else
                  v2 = p2 == "Pine Tree Forest"
                  _pc = 281
                end
              else
                if _pc <= 39 then
                  v2 = p2 == "Stump Field"
                  _pc = 291
                else
                  v2 = p1 == "CandyPlanter"
                  _pc = 279
                end
              end
            end
          else
            if _pc <= 90 then
              if _pc <= 71 then
                if _pc <= 65 then
                  if _pc <= 62 then
                    v2 = p2 == "Pepper Patch"
                    _pc = 65
                  else
                    if v2 then
                      _pc = 32
                    else
                      _pc = 90
                    end
                  end
                else
                  v2 = p2 == "Rose Field"
                  _pc = 292
                end
              else
                if _pc <= 77 then
                  v2 = p2 == "Strawberry Field"
                  _pc = 282
                else
                  if p3 ~= "Pineapple" then
                    _pc = 253
                  else
                    _pc = 273
                  end
                end
              end
            else
              if _pc <= 98 then
                if _pc <= 93 then
                  v2 = p1 == "TackyPlanter"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 98
                  end
                else
                  v2 = p2 == "Sunflower Field"
                  _pc = 283
                end
              else
                if _pc <= 102 then
                  if p3 ~= "Stinger" then
                    _pc = 130
                  else
                    _pc = 257
                  end
                else
                  v2 = p2 == "Rose Field"
                  _pc = 284
                end
              end
            end
          end
        else
          if _pc <= 141 then
            if _pc <= 130 then
              if _pc <= 120 then
                if _pc <= 111 then
                  if _pc <= 109 then
                    v2 = p2 == "Cactus Field"
                    if v2 then
                      _pc = 32
                    else
                      _pc = 111
                    end
                  else
                    v2 = p2 == "Cactus Field"
                    if v2 then
                      _pc = 32
                    else
                      _pc = 107
                    end
                  end
                else
                  v2 = p2 == "Sunflower Field"
                  _pc = 289
                end
              else
                if _pc <= 122 then
                  v2 = p3 == "JellyBeans"
                  if v2 then
                    _pc = 209
                  else
                    _pc = 199
                  end
                else
                  if p3 ~= "Whirligig" then
                    _pc = 242
                  else
                    _pc = 212
                  end
                end
              end
            else
              if _pc <= 136 then
                if _pc <= 134 then
                  v2 = p1 == "Heat-TreatedPlanter"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 136
                  end
                else
                  v2 = p2 == "Pineapple Patch"
                  _pc = 147
                end
              else
                if _pc <= 139 then
                  v2 = p1 == "HydroponicPlanter"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 158
                  end
                else
                  if p3 ~= "Oil" then
                    _pc = 151
                  else
                    _pc = 139
                  end
                end
              end
            end
          else
            if _pc <= 158 then
              if _pc <= 151 then
                if _pc <= 147 then
                  if _pc <= 145 then
                    v2 = p3 == "Neonberry"
                    if v2 then
                      _pc = 160
                    else
                      _pc = 32
                    end
                  else
                    if v2 then
                      _pc = 32
                    else
                      _pc = 145
                    end
                  end
                else
                  v2 = p3 == "Enzymes"
                  if v2 then
                    _pc = 134
                  else
                    _pc = 145
                  end
                end
              else
                if _pc <= 156 then
                  return p1 == "PesticidePlanter"
                else
                  v2 = p2 == "Sunflower Field"
                  _pc = 286
                end
              end
            else
              if _pc <= 164 then
                if _pc <= 160 then
                  v2 = p1 == "PlentyPlanter"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 156
                  end
                else
                  if p3 ~= "Glue" or p1 ~= "CandyPlanter" then
                    _pc = 141
                  else
                    _pc = 184
                  end
                end
              else
                if _pc <= 166 then
                  v2 = p1 == "Heat-TreatedPlanter"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 169
                  end
                else
                  v2 = p1 == "Red ClayPlanter"
                  _pc = 287
                end
              end
            end
          end
        end
      else
        if _pc <= 266 then
          if _pc <= 231 then
            if _pc <= 204 then
              if _pc <= 184 then
                if _pc <= 180 then
                  if _pc <= 178 then
                    if p3 ~= "RedExtract" then
                      _pc = 164
                    else
                      _pc = 166
                    end
                  else
                    v2 = p1 == "HydroponicPlanter"
                    if v2 then
                      _pc = 32
                    else
                      _pc = 178
                    end
                  end
                else
                  v2 = p2 == "Stump Field"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 141
                  end
                end
              else
                if _pc <= 199 then
                  if p3 ~= "BlueExtract" then
                    _pc = 178
                  else
                    _pc = 180
                  end
                else
                  v2 = p1 == "PlentyPlanter"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 214
                  end
                end
              end
            else
              if _pc <= 214 then
                if _pc <= 212 then
                  if _pc <= 209 then
                    v2 = p1 == "PlentyPlanter"
                    if v2 then
                      _pc = 32
                    else
                      _pc = 240
                    end
                  else
                    v2 = p2 == "Pine Tree Forest"
                    if v2 then
                      _pc = 32
                    else
                      _pc = 242
                    end
                  end
                else
                  if p1 == "Blue ClayPlanter" then
                    _pc = 221
                  else
                    _pc = 122
                  end
                end
              else
                if _pc <= 221 then
                  v2 = p2 == "Spider Field"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 122
                  end
                else
                  if v2 then
                    _pc = 32
                  else
                    _pc = 199
                  end
                end
              end
            end
          else
            if _pc <= 257 then
              if _pc <= 248 then
                if _pc <= 242 then
                  if _pc <= 240 then
                    v2 = p1 == "PetalPlanter"
                    _pc = 288
                  else
                    if p3 ~= "Micro-Converter" then
                      _pc = 122
                    else
                      _pc = 204
                    end
                  end
                else
                  v2 = p1 == "CandyPlanter"
                  _pc = 231
                end
              else
                if _pc <= 253 then
                  if p3 ~= "SunflowerSeed" then
                    _pc = 266
                  else
                    _pc = 93
                  end
                else
                  if p1 ~= "Heat-TreatedPlanter" then
                    _pc = 111
                  else
                    _pc = 109
                  end
                end
              end
            else
              if _pc <= 261 then
                if _pc <= 259 then
                  v2 = p1 == "Blue ClayPlanter"
                  if v2 then
                    _pc = 32
                  else
                    _pc = 120
                  end
                else
                  v2 = p2 == "Rose Field"
                  _pc = 293
                end
              else
                if _pc <= 264 then
                  v2 = p2 == "Blue Flower Field"
                  _pc = 285
                else
                  if p3 ~= "Honeysuckle" then
                    _pc = 102
                  else
                    _pc = 259
                  end
                end
              end
            end
          end
        else
          if _pc <= 284 then
            if _pc <= 280 then
              if _pc <= 278 then
                if _pc <= 275 then
                  if _pc <= 273 then
                    v2 = p2 == "Pineapple Patch"
                    if v2 then
                      _pc = 32
                    else
                      _pc = 253
                    end
                  else
                    if p3 ~= "Gumdrops" then
                      _pc = 278
                    else
                      _pc = 1
                    end
                  end
                else
                  if p3 ~= "Blueberry" then
                    _pc = 10
                  else
                    _pc = 3
                  end
                end
              else
                if _pc <= 279 then
                  if v2 then
                    _pc = 32
                  else
                    _pc = 26
                  end
                else
                  if v2 then
                    _pc = 32
                  else
                    _pc = 39
                  end
                end
              end
            else
              if _pc <= 282 then
                if _pc <= 281 then
                  if v2 then
                    _pc = 32
                  else
                    _pc = 10
                  end
                else
                  if v2 then
                    _pc = 32
                  else
                    _pc = 71
                  end
                end
              else
                if _pc <= 283 then
                  if v2 then
                    _pc = 32
                  else
                    _pc = 266
                  end
                else
                  if v2 then
                    _pc = 32
                  else
                    _pc = 130
                  end
                end
              end
            end
          else
            if _pc <= 289 then
              if _pc <= 287 then
                if _pc <= 286 then
                  if _pc <= 285 then
                    if v2 then
                      _pc = 32
                    else
                      _pc = 261
                    end
                  else
                    if v2 then
                      _pc = 32
                    else
                      _pc = 151
                    end
                  end
                else
                  if v2 then
                    _pc = 32
                  else
                    _pc = 164
                  end
                end
              else
                if _pc <= 288 then
                  if v2 then
                    _pc = 32
                  else
                    _pc = 248
                  end
                else
                  if v2 then
                    _pc = 32
                  else
                    _pc = 264
                  end
                end
              end
            else
              if _pc <= 291 then
                if _pc <= 290 then
                  if v2 then
                    _pc = 32
                  else
                    _pc = 278
                  end
                else
                  if v2 then
                    _pc = 32
                  else
                    _pc = 35
                  end
                end
              else
                if _pc <= 292 then
                  if v2 then
                    _pc = 32
                  else
                    _pc = 62
                  end
                else
                  if v2 then
                    _pc = 32
                  else
                    _pc = 102
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  Atlas.State.PlanterData.timer = function(p1, p2, p3)
    local k, v, v9, v12, v15, v19
    local _forStack = {}
    local _pc_1 = 5
    while _pc_1 do
      if _pc_1 <= 211 then
        if _pc_1 <= 96 then
          if _pc_1 <= 48 then
            if _pc_1 <= 39 then
              if _pc_1 <= 17 then
                if _pc_1 <= 5 then
                  if p1 then
                    _pc_1 = 265
                  else
                    _pc_1 = 39
                  end
                else
                  if v.Type ~= "Planter Tokens" then
                    _pc_1 = 264
                  else
                    _pc_1 = 241
                  end
                end
              else
                return
              end
            else
              if _pc_1 <= 41 then
                if _pc_1 <= 40 then
                  if p3 then
                    _pc_1 = 96
                  else
                    _pc_1 = 275
                  end
                else
                  return string.gsub(string.gsub(p1.Gui.Bar.TextLabel.Text, " %(", ": "), "%)", "") .. " (" .. Atlas.Movement.RawHelper(p1.Pos) .. ")"
                end
              else
                if 60 <= v12 / 60 then
                  _pc_1 = 192
                else
                  _pc_1 = 143
                end
              end
            end
          else
            if _pc_1 <= 67 then
              if _pc_1 <= 64 then
                if _pc_1 <= 57 then
                  v12 = 0
                  _pc_1 = 67
                else
                  v12 = k * 3600
                  _pc_1 = 67
                end
              else
                if p3 then
                  _pc_1 = 96
                else
                  _pc_1 = 275
                end
              end
            else
              if _pc_1 <= 92 then
                if _pc_1 <= 82 then
                  if v.Field ~= Atlas.Movement.RawHelper(p1.Pos) then
                    _pc_1 = 264
                  else
                    _pc_1 = 386
                  end
                else
                  v12 = nil
                  if Atlas.Config.planters.cycles.lastcycle then
                    _pc_1 = 282
                  else
                    _pc_1 = 40
                  end
                end
              else
                p3 = math.floor
                if v12 then
                  _pc_1 = 399
                else
                  _pc_1 = 255
                end
              end
            end
          end
        else
          if _pc_1 <= 143 then
            if _pc_1 <= 119 then
              if _pc_1 <= 109 then
                if _pc_1 <= 102 then
                  return
                else
                  k = Atlas.Config.planters.nectar.timetoharvest - p1.GrowthPercent * Atlas.Modules.PlanterTypes[p1.Type].MaxGrowth / 3600
                  if k < 0 then
                    _pc_1 = 57
                  else
                    _pc_1 = 64
                  end
                end
              else
                v19 = nil
                if Atlas.Config.autoquest.planters then
                  _pc_1 = 186
                else
                  _pc_1 = 384
                end
              end
            else
              if _pc_1 <= 138 then
                if _pc_1 <= 136 then
                  p3 = string.format("%02i:%02i", math.floor(v12 / 60), math.floor(v12 % 60))
                  if p2 then
                    _pc_1 = 205
                  else
                    _pc_1 = 176
                  end
                else
                  p3 = math.floor(v12) .. "s"
                  if p2 then
                    _pc_1 = 205
                  else
                    _pc_1 = 176
                  end
                end
              else
                if 60 < v12 then
                  _pc_1 = 136
                else
                  _pc_1 = 138
                end
              end
            end
          else
            if _pc_1 <= 192 then
              if _pc_1 <= 186 then
                if _pc_1 <= 176 then
                  return p3 .. " left"
                else
                  v19 = v12
                  if Atlas.State.Quests.planters then
                    _pc_1 = 400
                  else
                    _pc_1 = 384
                  end
                end
              else
                p3 = string.format("%02i:%02i:%02i", math.floor(v12 / 60 / 60), math.floor(v12 / 60 % 60), math.floor(v12 % 60))
                if p2 then
                  _pc_1 = 205
                else
                  _pc_1 = 176
                end
              end
            else
              if _pc_1 <= 210 then
                if _pc_1 <= 205 then
                  return p1.PotModel.Name .. ": " .. p3 .. " left" .. " (" .. Atlas.Movement.RawHelper(p1.Pos) .. ")"
                else
                  if k then
                    _pc_1 = 109
                  else
                    _pc_1 = 430
                  end
                end
              else
                table.remove(_forStack)
                _pc_1 = 384
              end
            end
          end
        end
      else
        if _pc_1 <= 334 then
          if _pc_1 <= 265 then
            if _pc_1 <= 254 then
              if _pc_1 <= 241 then
                if _pc_1 <= 235 then
                  v12 = nil
                  if Atlas.Config.planters.method ~= "Cycles" then
                    _pc_1 = 40
                  else
                    _pc_1 = 92
                  end
                else
                  if v.Field then
                    _pc_1 = 82
                  else
                    _pc_1 = 267
                  end
                end
              else
                if p2 then
                  _pc_1 = 41
                else
                  _pc_1 = 414
                end
              end
            else
              if _pc_1 <= 264 then
                if _pc_1 <= 255 then
                  return p3(p1.GrowthPercent * 100)
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc_1 = 269
                  else
                    _pc_1 = 211
                  end
                end
              else
                if Atlas.Config then
                  _pc_1 = 406
                else
                  _pc_1 = 102
                end
              end
            end
          else
            if _pc_1 <= 275 then
              if _pc_1 <= 269 then
                if _pc_1 <= 267 then
                  v19 = true
                  _pc_1 = 264
                else
                  v15 = v.Type == "Planter Items"
                  if v15 and Atlas.State.PlanterData.itemsquest(p1.Type, Atlas.Movement.RawHelper(p1.Pos), v.Item) then
                    _pc_1 = 378
                  else
                    _pc_1 = 17
                  end
                end
              else
                if v12 then
                  _pc_1 = 48
                else
                  _pc_1 = 254
                end
              end
            else
              if _pc_1 <= 310 then
                if _pc_1 <= 282 then
                  k = Atlas.Config.planters.cycles["cycle" .. Atlas.Config.planters.cycles.lastcycle]
                  v12 = nil
                  if k.harvestaftertime then
                    _pc_1 = 348
                  else
                    _pc_1 = 358
                  end
                else
                  v12 = k.timetoharvest * 3600 - (os.time() - Atlas.Config.planters.cycles.started)
                  if v12 < 0 then
                    _pc_1 = 334
                  else
                    _pc_1 = 358
                  end
                end
              else
                v12 = 0
                _pc_1 = 358
              end
            end
          end
        else
          if _pc_1 <= 399 then
            if _pc_1 <= 378 then
              if _pc_1 <= 358 then
                if _pc_1 <= 348 then
                  v12 = nil
                  if Atlas.Config.planters.cycles.started then
                    _pc_1 = 310
                  else
                    _pc_1 = 358
                  end
                else
                  if p3 then
                    _pc_1 = 96
                  else
                    _pc_1 = 275
                  end
                end
              else
                v19 = true
                _pc_1 = 264
              end
            else
              if _pc_1 <= 386 then
                if _pc_1 <= 384 then
                  k = not v19
                  if v19 then
                    _pc_1 = 210
                  else
                    _pc_1 = 432
                  end
                else
                  v19 = true
                  _pc_1 = 264
                end
              else
                return p3(v12)
              end
            end
          else
            if _pc_1 <= 414 then
              if _pc_1 <= 406 then
                if _pc_1 <= 400 then
                  k, v, v9 = ipairs(Atlas.State.Quests.planters)
                  v19 = nil
                  table.insert(_forStack, _prepGenIter(k, v, v9))
                  _pc_1 = 264
                else
                  v19 = v15
                  if Atlas.Config.autoquest.enabled then
                    _pc_1 = 119
                  else
                    _pc_1 = 384
                  end
                end
              else
                p1 = math.floor(p1.GrowthPercent * 100) .. "%"
                return p1
              end
            else
              if _pc_1 <= 430 then
                v12 = nil
                if v19 then
                  _pc_1 = 40
                else
                  _pc_1 = 235
                end
              else
                k = Atlas.Config.planters.method == "Nectar"
                if k and Atlas.Config.planters.nectar.harvestaftertime then
                  _pc_1 = 109
                else
                  _pc_1 = 430
                end
              end
            end
          end
        end
      end
    end
  end
  return
end

function M.registerTasks(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _toU32, _openUpv, _closeUpv, _prepGenIter = _RT._toU32, _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local v8, v9, v10, v11, v12, v13, v15, task_Planters
  _R[6] = nil
  Atlas.Features.GetActivePlanters = function()
    if Atlas.Runtime and Atlas.Runtime.hasGetUpvalue and not Atlas.Runtime.hasGetUpvalue() then
      return nil
    end
    local list = Atlas.Runtime and Atlas.Runtime.getUpvalue and Atlas.Runtime.getUpvalue(Atlas.GameModules and Atlas.GameModules.CheckNearbyPlanters, 1)
    if type(list) == "table" then
      return list
    end
    return nil
  end
  v8 = (function(_c1_1)
    return function(ctx, p2, p3, p4)
      local v1, now, now2, now3
      if p2.Collected then
        return true
      elseif p2.Active then
        Atlas.UI.Console.status(nil, "Harvesting", p3, "in", p4)
        if Atlas.Movement.WalkTo(ctx, p2.Pos, p3) then
          Atlas.TaskManager.task1.priority = 0
          now = os.clock()
          now2 = nil
          p2.Collected = true
          Atlas.Events.PlanterModelCollect:FireServer(p2.ActorID)
          while p2.Active and os.clock() - now < 10 do
            Atlas.Services.RunService.Heartbeat:Wait()
            if Atlas.Player.Humanoid.Health ~= 0 then
              if ctx.cancelled then
                if p2.Active then
                  p2.Collected = nil
                end
                return true
              end
            else
              ctx.cancelled = nil
            end
          end
          if p2.Active then
            p2.Collected = nil
            Atlas.UI.Console.warn("Failed to harvest", p3, "in", p4)
            return true
          else
            v1 = Atlas.Webhooks.stats
            v1["Total Planters"] = (v1["Total Planters"] or 0) + 1
            Atlas.Movement.GetFieldAtPos(p4)
            now3 = os.clock()
            now = {
                loot = true,
                loot2 = true,
                ignoreflower = true,
                ignoremats = true,
                ignoreconvert = true,
                ignorestatus = true,
              }
            while true do
              if os.clock() - now3 < 8 and Atlas.Services.RunService.Heartbeat:Wait() then
                if Atlas.Player.Humanoid.Health ~= 0 then
                  if ctx.cancelled then
                    return true
                  else
                    if _c1_1("planters", now) then
                      now2 = os.clock()
                      if not now2 then
                        continue
                      end
                    elseif not now2 then
                      continue
                    end
                    if not (0.25 < os.clock() - now2) then
                      continue
                    end
                  end
                else
                  ctx.cancelled = nil
                  now2 = os.clock() + 300
                  now3 = os.clock() - 12
                  continue
                end
              end
              Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.planters
              return true
            end
          end
        else
          return true
        end
      else
        return true
      end
    end
  end)(Atlas.Features.SetTaskContext)
  local NON_PLANTABLE_FIELDS = { ["Ant Field"] = true }
  local _plantFailCooldown = {}
  v9 = function(ctx, p2, p3, p4)
    local i, v2, v6, now, v40, v46
    if type(p3) ~= "string" or NON_PLANTABLE_FIELDS[p3] then
      return
    end
    if Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "antchallenge" then
      return
    end
    local fz = workspace and workspace:FindFirstChild("FlowerZones")
    local targetZone = fz and fz:FindFirstChild(p3)
    if not targetZone then
      return
    end
    local failKey = tostring(p2) .. "|" .. p3
    if _plantFailCooldown[failKey] and os.clock() < _plantFailCooldown[failKey] then
      return
    end
    v40 = Atlas.UI.Console.status
    if p4 then
      v46 = "(" .. p4 .. ")"
      if not v46 then
        v46 = ""
      end
    else
      v46 = ""
    end
    v40(v6, "Planting", p2, "in", p3, v46)
    if Atlas.Movement.WalkTo(ctx, targetZone.Position, p3) then
      if Atlas.Movement.DeployGlider then
        Atlas.Movement.DeployGlider(ctx)
      end
      if ctx.cancelled then
        return
      end
      local curFieldNow = Atlas.Player and Atlas.Player.HRP and Atlas.Movement and Atlas.Movement.RawHelper
        and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position)
      if curFieldNow and (NON_PLANTABLE_FIELDS[curFieldNow] or curFieldNow ~= p3) then
        _plantFailCooldown[failKey] = os.clock() + 30
        return
      end
      Atlas.Events.PlayerActivesCommand:FireServer({ Name = p2 })
      now = os.clock()
      while true do
        if ctx.cancelled then
          return
        elseif not (os.clock() - now < 10) or not Atlas.Services.RunService.Heartbeat:Wait() then
          _plantFailCooldown[failKey] = os.clock() + 120
          return
        else
          local _pl = Atlas.Features.GetActivePlanters()
          if type(_pl) ~= "table" then
            return
          end
          for i, v2 in ipairs(_pl) do
            if v2.IsMine and not (v2.PotModel.Name ~= p2) then
              _plantFailCooldown[failKey] = nil
              return true
            end
          end
        end
      end
    else
      return true
    end
  end
  v10 = function(p1, p2)
    local i, item
    for i, item in ipairs(p1) do
      if item.IsMine and not (item.PotModel.Name ~= p2) then
        return item
      end
    end
    return
  end
  v11 = function()
    local k, v, v4, v5, v9
    v9 = Atlas.Features.GetActivePlanters()
    if type(v9) ~= "table" then
      return
    end
    k, v, v4 = ipairs(v9)
    v5 = 0
    for k, v in k, v, v4 do
      if v.IsMine then
        v5 = v5 + 1
      end
    end
    if v5 < 3 then
      return v9
    else
      return
    end
  end
  v12 = function(p1)
    local k, v
    for k, v in pairs(Atlas.State.PlanterData.planters) do
      if v.DisplayName == p1 then
        return k
      end
    end
    return
  end
  v13 = (function(_c1_1)
    return function(p1, p2, p3, p4, p5)
      local v2, i, item, v11, k, v14, v15, k2, v, v18, k3, v3
      local v22, v24, v25
      local _forStack_1 = {}
      local _pc_1 = 12
      while _pc_1 do
        if _pc_1 <= 66 then
          if _pc_1 <= 41 then
            if _pc_1 <= 31 then
              if _pc_1 <= 26 then
                if _pc_1 <= 12 then
                  if p2 then
                    _pc_1 = 119
                  else
                    _pc_1 = 117
                  end
                else
                  table.remove(_forStack_1)
                  if v24 then
                    _pc_1 = 72
                  else
                    _pc_1 = 70
                  end
                end
              else
                if _pc_1 <= 28 then
                  v18 = v3.DisplayName
                  if p4[v18] and p5[k3] and not _c1_1(p1, v18) then
                    _pc_1 = 34
                  else
                    _pc_1 = 31
                  end
                else
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k3 = _gv0
                    v3 = _gv1
                    _pc_1 = 28
                  else
                    _pc_1 = 26
                  end
                end
              end
            else
              if _pc_1 <= 37 then
                if _pc_1 <= 34 then
                  local _gScore = v3.GrowthFields[k] or 0
                  if v24 == nil or _gScore > v24 then
                    v24 = _gScore
                    v25 = v18
                  end
                  _pc_1 = 31
                else
                  v25 = v18
                  _pc_1 = 31
                end
              else
                if _pc_1 <= 39 then
                  if v24 == nil or 0 > v24 then
                    v24 = 0
                    v25 = v18
                  end
                  _pc_1 = 31
                else
                  k3, v3, v22 = pairs(Atlas.State.PlanterData.planters)
                  v24 = nil
                  v25 = nil
                  table.insert(_forStack_1, _prepGenIter(k3, v3, v22))
                  _pc_1 = 31
                end
              end
            end
          else
            if _pc_1 <= 53 then
              if _pc_1 <= 50 then
                if _pc_1 <= 49 then
                  v2 = nil
                  _pc_1 = 50
                else
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    v = _gv1
                    _pc_1 = 66
                  else
                    _pc_1 = 51
                  end
                end
              else
                if _pc_1 <= 51 then
                  table.remove(_forStack_1)
                  if v2 then
                    _pc_1 = 70
                  else
                    _pc_1 = 57
                  end
                else
                  return item, v11
                end
              end
            else
              if _pc_1 <= 58 then
                if _pc_1 <= 57 then
                  if p3 then
                    _pc_1 = 84
                  else
                    _pc_1 = 41
                  end
                else
                  do local _i, _s, _c = ipairs(p1); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                  _pc_1 = 49
                end
              else
                if _pc_1 <= 63 then
                  v2 = true
                  _pc_1 = 51
                else
                  p2 = v.IsMine
                  if p2 and Atlas.Movement.RawHelper(v.Pos) == k then
                    _pc_1 = 63
                  else
                    _pc_1 = 49
                  end
                end
              end
            end
          end
        else
          if _pc_1 <= 96 then
            if _pc_1 <= 79 then
              if _pc_1 <= 72 then
                if _pc_1 <= 70 then
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    if NON_PLANTABLE_FIELDS[k] then
                      _pc_1 = 70
                    else
                      _pc_1 = 58
                    end
                  else
                    _pc_1 = 53
                  end
                else
                  if i < v24 then
                    _pc_1 = 77
                  else
                    _pc_1 = 70
                  end
                end
              else
                if _pc_1 <= 77 then
                  i = v24
                  item = v25
                  v11 = k
                  _pc_1 = 70
                else
                  v24 = 0
                  _pc_1 = 82
                end
              end
            else
              if _pc_1 <= 84 then
                if _pc_1 <= 82 then
                  v25 = v2.DisplayName
                  if v24 then
                    _pc_1 = 72
                  else
                    _pc_1 = 70
                  end
                else
                  v2 = Atlas.State.PlanterData.planters[p3]
                  v24 = v2.GrowthFields[k]
                  if v24 then
                    _pc_1 = 82
                  else
                    _pc_1 = 79
                  end
                end
              else
                if _pc_1 <= 89 then
                  k, v14, v15 = pairs(k2)
                  i = -1
                  item = nil
                  v11 = nil
                  table.insert(_forStack_1, _prepGenIter(k, v14, v15))
                  _pc_1 = 70
                else
                  if Atlas.State.FieldTokens[item] and not NON_PLANTABLE_FIELDS[item] then
                    _pc_1 = 101
                  else
                    _pc_1 = 135
                  end
                end
              end
            end
          else
            if _pc_1 <= 117 then
              if _pc_1 <= 101 then
                if _pc_1 <= 98 then
                  table.remove(_forStack_1)
                  _pc_1 = 89
                else
                  k2[item] = true
                  _pc_1 = 135
                end
              else
                if _pc_1 <= 109 then
                  do local _i, _s, _c = ipairs(p2); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                  _pc_1 = 135
                else
                  k2 = Atlas.State.FieldTokens
                  if p2 then
                    _pc_1 = 109
                  else
                    _pc_1 = 89
                  end
                end
              end
            else
              if _pc_1 <= 133 then
                if _pc_1 <= 119 then
                  k2 = {}
                  if k2 then
                    _pc_1 = 133
                  else
                    _pc_1 = 117
                  end
                else
                  if p2 then
                    _pc_1 = 109
                  else
                    _pc_1 = 89
                  end
                end
              else
                local _lf = _forStack_1[#_forStack_1]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i = _gv0
                  item = _gv1
                  _pc_1 = 96
                else
                  _pc_1 = 98
                end
              end
            end
          end
        end
      end
    end
  end)(v10)
  _R[14] = 0 --[[vm_key_m]] + 28722382
  v15 = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5, _c1_6, _u1_7, _u1_8)
    return function(ctx, p2)
      local v1, v2, v, v4, v5, v6, v7, name, i, item, name2, v12
      local v13, v14, v15, v17, name3, v20, v22, i2, item2, v36, k, v3
      local v39, k2, v8, k3, v9, v46, k4, i3, item3, k5, v10, v55
      local k6, v11, v58, k7, v16, v61, k8, v18, k9, v19, i4, item4
      local k10, v21, i5, item5, k11, v23, k12, v24, k13, v25, k14, v26
      local k15, v27
      local _forStack_3 = {}
      local _nectarPasses = 0
      local _pc_3 = 711
      while _pc_3 do
        if _pc_3 <= 1276 then
          if _pc_3 <= 694 then
            if _pc_3 <= 299 then
              if _pc_3 <= 132 then
                if _pc_3 <= 70 then
                  if _pc_3 <= 55 then
                    if _pc_3 <= 17 then
                      if _pc_3 <= 9 then
                        if _pc_3 <= 3 then
                          if _c1_1(ctx, item, name3, v14) then
                            _pc_3 = 1040
                          else
                            _pc_3 = 659
                          end
                        else
                          v22 = k2
                          if Atlas.Config.planters.enabled then
                            _pc_3 = 549
                          else
                            _pc_3 = 829
                          end
                        end
                      else
                        table.remove(_forStack_3)
                        _pc_3 = 988
                      end
                    else
                      if _pc_3 <= 29 then
                        if _pc_3 <= 20 then
                          v2 = v5.GrowthPercent * 100 >= v7.harvestat
                          _pc_3 = 2151
                        else
                          return true
                        end
                      else
                        v5 = true
                        _pc_3 = 76
                      end
                    end
                  else
                    if _pc_3 <= 65 then
                      if _pc_3 <= 62 then
                        if _pc_3 <= 59 then
                          v22 = v6.lastcycle + 1
                          if v22 then
                            _pc_3 = 1041
                          else
                            _pc_3 = 829
                          end
                        else
                          v22 = nil
                          if v5 then
                            _pc_3 = 828
                          else
                            _pc_3 = 59
                          end
                        end
                      else
                        if v6.lastcycle ~= 5 then
                          _pc_3 = 62
                        else
                          _pc_3 = 67
                        end
                      end
                    else
                      if _pc_3 <= 69 then
                        if _pc_3 <= 67 then
                          v22 = 1
                          if v22 then
                            _pc_3 = 1041
                          else
                            _pc_3 = 829
                          end
                        else
                          v5 = nil
                          _pc_3 = 70
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          v2 = _gv0
                          v = _gv1
                          _pc_3 = 71
                        else
                          _pc_3 = 76
                        end
                      end
                    end
                  end
                else
                  if _pc_3 <= 101 then
                    if _pc_3 <= 83 then
                      if _pc_3 <= 76 then
                        if _pc_3 <= 71 then
                          if v.IsMine and v.GrowthPercent * 100 < v7.harvestat then
                            _pc_3 = 55
                          else
                            _pc_3 = 69
                          end
                        else
                          table.remove(_forStack_3)
                          v22 = nil
                          if v5 then
                            _pc_3 = 828
                          else
                            _pc_3 = 65
                          end
                        end
                      else
                        v2 = i.harvestaftertime
                        if v2 then
                          _pc_3 = 127
                        else
                          _pc_3 = 99
                        end
                      end
                    else
                      if _pc_3 <= 99 then
                        if _pc_3 <= 89 then
                          v2 = v4.GrowthPercent * 100 >= i.harvestat
                          _pc_3 = 2143
                        else
                          name3 = true
                          _pc_3 = 660
                        end
                      else
                        v2 = i.harvestatpercentage
                        if v2 then
                          _pc_3 = 89
                        else
                          _pc_3 = 83
                        end
                      end
                    end
                  else
                    if _pc_3 <= 120 then
                      if _pc_3 <= 117 then
                        if _pc_3 <= 113 then
                          v2 = v4.GrowthPercent == 1
                          if v2 then
                            _pc_3 = 120
                          else
                            _pc_3 = 101
                          end
                        else
                          v1 = v1 - 528087369
                          _pc_3 = 99
                        end
                      else
                        v6 = Atlas.Movement.RawHelper(v4.Pos)
                        v1 = _toU32(v1 + _u1_8[1][_u1_8[2]])
                        if _c1_1(ctx, v4, v5, v6) then
                          _pc_3 = 129
                        else
                          _pc_3 = 117
                        end
                      end
                    else
                      if _pc_3 <= 129 then
                        if _pc_3 <= 127 then
                          v2 = name.started
                          _pc_3 = 2144
                        else
                          return true
                        end
                      else
                        do local _i, _s, _c = ipairs(p2); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                        _pc_3 = 69
                      end
                    end
                  end
                end
              else
                if _pc_3 <= 188 then
                  if _pc_3 <= 171 then
                    if _pc_3 <= 144 then
                      if _pc_3 <= 141 then
                        if _pc_3 <= 137 then
                          if Atlas.Config.planters.method ~= "Nectar" then
                            _pc_3 = 295
                          else
                            _pc_3 = 706
                          end
                        else
                          table.remove(_forStack_3)
                          _pc_3 = 721
                        end
                      else
                        v2 = v4 ~= "Sticker Planter"
                        _pc_3 = 2150
                      end
                    else
                      if _pc_3 <= 170 then
                        if _pc_3 <= 153 then
                          v2 = not v20[name]
                          _pc_3 = 2148
                        else
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            v5 = _gv0
                            v6 = _gv1
                            _pc_3 = 2142
                          else
                            _pc_3 = 17
                          end
                        end
                      else
                        v2 = name ~= "Festive Planter"
                        _pc_3 = 2145
                      end
                    end
                  else
                    if _pc_3 <= 180 then
                      if _pc_3 <= 175 then
                        if _pc_3 <= 173 then
                          v2 = name ~= "Sticker Planter"
                          _pc_3 = 2146
                        else
                          if v7.GrowthPercent == 1 then
                            _pc_3 = 2056
                          else
                            _pc_3 = 280
                          end
                        end
                      else
                        v2 = name ~= "Ticket Planter"
                        if v2 then
                          _pc_3 = 173
                        else
                          _pc_3 = 175
                        end
                      end
                    else
                      if _pc_3 <= 184 then
                        if _pc_3 <= 182 then
                          name3 = nil
                          table.insert(_forStack_3, { kind = "num", cur = 1 - 1, lim = 3, step = 1 })
                          _pc_3 = 753
                        else
                          v2 = v5 ~= "Ticket Planter"
                          if v2 then
                            _pc_3 = 193
                          else
                            _pc_3 = 190
                          end
                        end
                      else
                        v2 = v5 ~= "Festive Planter"
                        _pc_3 = 2157
                      end
                    end
                  end
                else
                  if _pc_3 <= 263 then
                    if _pc_3 <= 204 then
                      if _pc_3 <= 193 then
                        if _pc_3 <= 190 then
                          if v4.GrowthPercent == 1 then
                            _pc_3 = 113
                          else
                            _pc_3 = 660
                          end
                        else
                          v2 = v5 ~= "Sticker Planter"
                          _pc_3 = 2147
                        end
                      else
                        do local _i, _s, _c = ipairs(Atlas.State.Quests.planters); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                        _pc_3 = 170
                      end
                    else
                      if _pc_3 <= 250 then
                        if _pc_3 <= 237 then
                          Atlas.State.Quests:Refresh()
                          _pc_3 = 250
                        else
                          if Atlas.Config.autoquest.enabled and Atlas.Config.autoquest.planters and Atlas.State.Quests.planters[1] then
                            _pc_3 = 204
                          else
                            _pc_3 = 988
                          end
                        end
                      else
                        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.enabled, false)
                        Atlas.UI.Notify("Auto Planters", "You must select a harvest condition")
                        _pc_3 = 299
                      end
                    end
                  else
                    if _pc_3 <= 281 then
                      if _pc_3 <= 280 then
                        if _pc_3 <= 275 then
                          if Atlas.Config.autoquest.enabled and (Atlas.Config.autoquest.planters and os.clock() - Atlas.State.Quests.lastcheck > 0.25) then
                            _pc_3 = 237
                          else
                            _pc_3 = 250
                          end
                        else
                          local _lf = _forStack_3[#_forStack_3]
                          _lf.cur = _lf.cur + _lf.step
                          if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                            v2 = _lf.cur
                            _pc_3 = 285
                          else
                            _pc_3 = 1033
                          end
                        end
                      else
                        v2 = v4 ~= "Festive Planter"
                        _pc_3 = 2149
                      end
                    else
                      if _pc_3 <= 295 then
                        if _pc_3 <= 285 then
                          v7 = p2[v2]
                          name = v7.PotModel.Name
                          v2 = v7.IsMine
                          if v2 then
                            _pc_3 = 153
                          else
                            _pc_3 = 280
                          end
                        else
                          if Atlas.Config.planters.method ~= "Cycles" or not v22 then
                            _pc_3 = 587
                          else
                            _pc_3 = 743
                          end
                        end
                      else
                        v1 = v1 - 528087369
                        v22 = name2
                        _pc_3 = 829
                      end
                    end
                  end
                end
              end
            else
              if _pc_3 <= 515 then
                if _pc_3 <= 453 then
                  if _pc_3 <= 377 then
                    if _pc_3 <= 355 then
                      if _pc_3 <= 324 then
                        if _pc_3 <= 305 then
                          v4 = not next(v2.causticp)
                          _pc_3 = 579
                        else
                          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.enabled, false)
                          Atlas.UI.Notify("Auto Planters", "You must select at least one planter")
                          _pc_3 = 299
                        end
                      else
                        v2 = Atlas.Config.planters.nectar
                        v1 = _toU32(v1 + _u1_8[1][_u1_8[2]])
                        if v2.allowedplanters and next(v2.allowedplanters) then
                          _pc_3 = 546
                        else
                          _pc_3 = 324
                        end
                      end
                    else
                      if _pc_3 <= 373 then
                        if _pc_3 <= 359 then
                          v6 = Atlas.Config.planters.cycles
                          if v6.lastcycle then
                            _pc_3 = 513
                          else
                            _pc_3 = 373
                          end
                        else
                          v22 = 1
                          _pc_3 = 1041
                        end
                      else
                        Atlas.UI.Notify("Auto Planters", "You must select a harvest condition")
                        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.enabled, false)
                        v1 = v1 + 349257206 - 349257206
                        v22 = v58
                        if v22 then
                          _pc_3 = 1041
                        else
                          _pc_3 = 829
                        end
                      end
                    end
                  else
                    if _pc_3 <= 419 then
                      if _pc_3 <= 412 then
                        if _pc_3 <= 406 then
                          v22 = 1
                          _pc_3 = 1041
                        else
                          v1 = v1 - 528087369
                          _pc_3 = 473
                        end
                      else
                        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.enabled, false)
                        Atlas.UI.Notify("Auto Planters", "You must enable at least one planter to plant")
                        _pc_3 = 495
                      end
                    else
                      if _pc_3 <= 445 then
                        if _pc_3 <= 442 then
                          v5 = true
                          _pc_3 = 453
                        else
                          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.manual["harvest" .. v2], false)
                          Atlas.UI.Notify("Auto Planters", "You must select a harvest condition")
                          v1 = v1 - 528087369
                          _pc_3 = 473
                        end
                      else
                        v1 = _toU32(v1 + _u1_8[1][_u1_8[2]])
                        if v.harvest then
                          _pc_3 = 508
                        else
                          _pc_3 = 412
                        end
                      end
                    end
                  end
                else
                  if _pc_3 <= 495 then
                    if _pc_3 <= 474 then
                      if _pc_3 <= 473 then
                        if _pc_3 <= 458 then
                          if Atlas.Config.planters.method ~= "Manual" then
                            _pc_3 = 495
                          else
                            _pc_3 = 474
                          end
                        else
                          local _lf = _forStack_3[#_forStack_3]
                          _lf.cur = _lf.cur + _lf.step
                          if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                            v2 = _lf.cur
                            _pc_3 = 476
                          else
                            _pc_3 = 510
                          end
                        end
                      else
                        v5 = v36
                        v6 = k12
                        table.insert(_forStack_3, { kind = "num", cur = 1 - 1, lim = 3, step = 1 })
                        _pc_3 = 473
                      end
                    else
                      if _pc_3 <= 488 then
                        if _pc_3 <= 476 then
                          v = Atlas.Config.planters.manual["planter" .. v2]
                          if v.plant then
                            _pc_3 = 442
                          else
                            _pc_3 = 453
                          end
                        else
                          v6 = true
                          _pc_3 = 412
                        end
                      else
                        v22 = nil
                        _pc_3 = 829
                      end
                    end
                  else
                    if _pc_3 <= 508 then
                      if _pc_3 <= 500 then
                        if _pc_3 <= 499 then
                          if v5 then
                            _pc_3 = 495
                          else
                            _pc_3 = 419
                          end
                        else
                          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.enabled, false)
                          Atlas.UI.Notify("Auto Planters", "You must enable at least one planter to harvest")
                          _pc_3 = 495
                        end
                      else
                        if v.harvestatpercentage or v.harvestaftertime then
                          _pc_3 = 488
                        else
                          _pc_3 = 445
                        end
                      end
                    else
                      if _pc_3 <= 513 then
                        if _pc_3 <= 510 then
                          table.remove(_forStack_3)
                          if v6 then
                            _pc_3 = 499
                          else
                            _pc_3 = 500
                          end
                        else
                          if v6.started then
                            _pc_3 = 515
                          else
                            _pc_3 = 406
                          end
                        end
                      else
                        v7 = v6["cycle" .. v6.lastcycle]
                        if v7.harvestatpercentage or v7.harvestaftertime then
                          _pc_3 = 736
                        else
                          _pc_3 = 377
                        end
                      end
                    end
                  end
                end
              else
                if _pc_3 <= 633 then
                  if _pc_3 <= 579 then
                    if _pc_3 <= 549 then
                      if _pc_3 <= 546 then
                        if _pc_3 <= 523 then
                          if v2.harvestatpercentage or v2.harvestaftertime then
                            _pc_3 = 299
                          else
                            _pc_3 = 263
                          end
                        else
                          if v2.comforting or (v2.motivating or (v2.satisfying or v2.refreshing or v2.invigorating)) then
                            _pc_3 = 523
                          else
                            _pc_3 = 554
                          end
                        end
                      else
                        if Atlas.Config.planters.method ~= "Nectar" then
                          _pc_3 = 568
                        else
                          _pc_3 = 355
                        end
                      end
                    else
                      if _pc_3 <= 568 then
                        if _pc_3 <= 554 then
                          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.enabled, false)
                          Atlas.UI.Notify("Auto Planters", "You must select at least one nectar type")
                          _pc_3 = 299
                        else
                          if Atlas.Config.planters.method ~= "Cycles" then
                            _pc_3 = 458
                          else
                            _pc_3 = 359
                          end
                        end
                      else
                        if v4 then
                          _pc_3 = 671
                        else
                          _pc_3 = 9
                        end
                      end
                    end
                  else
                    if _pc_3 <= 621 then
                      if _pc_3 <= 607 then
                        if _pc_3 <= 587 then
                          name3 = nil
                          if Atlas.Config.planters.method ~= "Manual" then
                            _pc_3 = 721
                          else
                            _pc_3 = 182
                          end
                        else
                          v2 = v5.GrowthPercent * Atlas.Modules.PlanterTypes[v5.Type].MaxGrowth / 3600 >= v7.timetoharvest
                          v1 = _toU32(_toU32(v1 + 0 --[[vm_key_Dp]]) + 1049121454)
                          _pc_3 = 844
                        end
                      else
                        do local _i, _s, _c = ipairs(p2); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                        _pc_3 = 659
                      end
                    else
                      if _pc_3 <= 630 then
                        if _pc_3 <= 627 then
                          v2 = not v5.Puffshroom
                          if v2 then
                            _pc_3 = 657
                          else
                            _pc_3 = 753
                          end
                        else
                          v = v7.ignoresmoking
                          v2 = not v
                          if v then
                            _pc_3 = 627
                          else
                            _pc_3 = 633
                          end
                        end
                      else
                        if v2 then
                          _pc_3 = 657
                        else
                          _pc_3 = 753
                        end
                      end
                    end
                  end
                else
                  if _pc_3 <= 657 then
                    if _pc_3 <= 640 then
                      if _pc_3 <= 637 then
                        if _pc_3 <= 634 then
                          table.remove(_forStack_3)
                          _pc_3 = 721
                        else
                          v2 = v5
                          if v2 then
                            _pc_3 = 630
                          else
                            _pc_3 = 753
                          end
                        end
                      else
                        v2 = not v20[v4]
                        if v2 then
                          _pc_3 = 630
                        else
                          _pc_3 = 753
                        end
                      end
                    else
                      if _pc_3 <= 651 then
                        if _pc_3 <= 644 then
                          v7 = Atlas.Config.planters.manual["planter" .. v6]
                          if v7.harvest then
                            _pc_3 = 651
                          else
                            _pc_3 = 753
                          end
                        else
                          v4 = v7.planter
                          v5 = _c1_2(p2, v4)
                          if v5 then
                            _pc_3 = 640
                          else
                            _pc_3 = 637
                          end
                        end
                      else
                        v2 = v4 ~= "Ticket Planter"
                        if v2 then
                          _pc_3 = 144
                        else
                          _pc_3 = 895
                        end
                      end
                    end
                  else
                    if _pc_3 <= 671 then
                      if _pc_3 <= 660 then
                        if _pc_3 <= 659 then
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            i = _gv0
                            item = _gv1
                            _pc_3 = 865
                          else
                            _pc_3 = 891
                          end
                        else
                          local _lf = _forStack_3[#_forStack_3]
                          _lf.cur = _lf.cur + _lf.step
                          if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                            v2 = _lf.cur
                            _pc_3 = 685
                          else
                            _pc_3 = 141
                          end
                        end
                      else
                        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.enabled, false)
                        Atlas.UI.Notify("Auto Monthly Rewards", "You must select at least one planter")
                        _pc_3 = 9
                      end
                    else
                      if _pc_3 <= 685 then
                        v4 = p2[v2]
                        v5 = v4.PotModel.Name
                        v2 = v4.IsMine
                        if v2 then
                          _pc_3 = 717
                        else
                          _pc_3 = 660
                        end
                      else
                        v2 = v7.harvestatpercentage
                        if v2 then
                          _pc_3 = 20
                        else
                          _pc_3 = 876
                        end
                      end
                    end
                  end
                end
              end
            end
          else
            if _pc_3 <= 1007 then
              if _pc_3 <= 852 then
                if _pc_3 <= 754 then
                  if _pc_3 <= 717 then
                    if _pc_3 <= 706 then
                      if _pc_3 <= 700 then
                        if _pc_3 <= 696 then
                          v = i.ignoresmoking
                          v2 = not v
                          if v then
                            _pc_3 = 700
                          else
                            _pc_3 = 716
                          end
                        else
                          v2 = not v4.Puffshroom
                          if v2 then
                            _pc_3 = 184
                          else
                            _pc_3 = 660
                          end
                        end
                      else
                        item = Atlas.Config.planters.nectar
                        name3 = nil
                        table.insert(_forStack_3, { kind = "num", cur = #p2 - -1, lim = 1, step = -1 })
                        _pc_3 = 280
                      end
                    else
                      if _pc_3 <= 716 then
                        if _pc_3 <= 711 then
                          v1 = bit32.bxor(160774456, 0)
                          v20 = {}
                          v2 = Atlas.Config.planters.rewards
                          if v2.enabled and not (v2.smoothie or v2.swirled and (v2.swirledp and next(v2.swirledp))) then
                            _pc_3 = 832
                          else
                            _pc_3 = 9
                          end
                        else
                          if v2 then
                            _pc_3 = 184
                          else
                            _pc_3 = 660
                          end
                        end
                      else
                        v2 = not v20[v5]
                        _pc_3 = 2152
                      end
                    end
                  else
                    if _pc_3 <= 736 then
                      if _pc_3 <= 728 then
                        if _pc_3 <= 721 then
                          k3, v9, v46 = ipairs(p2)
                          v2 = 0
                          table.insert(_forStack_3, _prepGenIter(k3, v9, v46))
                          _pc_3 = 1058
                        else
                          v22 = 1
                          if v22 then
                            _pc_3 = 1041
                          else
                            _pc_3 = 829
                          end
                        end
                      else
                        if v7.harvestaftertime and v7.timetoharvest * 3600 < os.time() - v6.started then
                          _pc_3 = 2054
                        else
                          _pc_3 = 775
                        end
                      end
                    else
                      if _pc_3 <= 753 then
                        if _pc_3 <= 743 then
                          name = Atlas.Config.planters.cycles
                          i = name["cycle" .. v22]
                          name3 = nil
                          table.insert(_forStack_3, { kind = "num", cur = #p2 - -1, lim = 1, step = -1 })
                          _pc_3 = 660
                        else
                          local _lf = _forStack_3[#_forStack_3]
                          _lf.cur = _lf.cur + _lf.step
                          if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                            v6 = _lf.cur
                            _pc_3 = 644
                          else
                            _pc_3 = 634
                          end
                        end
                      else
                        v = v2.causticp
                        v4 = not v
                        _pc_3 = 2153
                      end
                    end
                  end
                else
                  if _pc_3 <= 805 then
                    if _pc_3 <= 775 then
                      if _pc_3 <= 760 then
                        if _pc_3 <= 757 then
                          v2 = not v7.Puffshroom
                          if v2 then
                            _pc_3 = 180
                          else
                            _pc_3 = 280
                          end
                        else
                          v = item.ignoresmoking
                          v2 = not v
                          if v then
                            _pc_3 = 757
                          else
                            _pc_3 = 2119
                          end
                        end
                      else
                        v22 = i2
                        if v7.harvestatpercentage then
                          _pc_3 = 132
                        else
                          _pc_3 = 828
                        end
                      end
                    else
                      if _pc_3 <= 800 then
                        if _pc_3 <= 792 then
                          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.quests.planters, false)
                          Atlas.UI.Notify("Auto Quest Planters", "You must select at least one planter")
                          return
                        else
                          if v then
                            _pc_3 = 792
                          else
                            _pc_3 = 275
                          end
                        end
                      else
                        v = not next(Atlas.Config.autoquest.allowedplanters)
                        _pc_3 = 800
                      end
                    end
                  else
                    if _pc_3 <= 832 then
                      if _pc_3 <= 829 then
                        if _pc_3 <= 828 then
                          if v22 then
                            _pc_3 = 1041
                          else
                            _pc_3 = 829
                          end
                        else
                          if Atlas.Config.autoquest.enabled and Atlas.Config.autoquest.planters then
                            _pc_3 = 857
                          else
                            _pc_3 = 275
                          end
                        end
                      else
                        v = v2.caustic
                        v4 = not v
                        if v then
                          _pc_3 = 754
                        else
                          _pc_3 = 579
                        end
                      end
                    else
                      if _pc_3 <= 844 then
                        if _pc_3 <= 842 then
                          do local _i, _s, _c = ipairs(p2); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                          _pc_3 = 992
                        else
                          name3 = true
                          if v2 then
                            _pc_3 = 882
                          else
                            _pc_3 = 753
                          end
                        end
                      else
                        if v6.Type ~= "Planter Tokens" then
                          _pc_3 = 1082
                        else
                          _pc_3 = 842
                        end
                      end
                    end
                  end
                end
              else
                if _pc_3 <= 927 then
                  if _pc_3 <= 891 then
                    if _pc_3 <= 876 then
                      if _pc_3 <= 865 then
                        if _pc_3 <= 857 then
                          v2 = Atlas.Config.autoquest.allowedplanters
                          v = not v2
                          if v2 then
                            _pc_3 = 805
                          else
                            _pc_3 = 800
                          end
                        else
                          if not item.IsMine then
                            _pc_3 = 659
                          else
                            v14 = Atlas.Movement.RawHelper(item.Pos)
                            if Atlas.State.PlanterData.itemsquest(item.Type, v14, v6.Item) then
                              _pc_3 = 983
                            else
                              _pc_3 = 659
                            end
                          end
                        end
                      else
                        v2 = v7.harvestaftertime
                        if v2 then
                          _pc_3 = 607
                        else
                          _pc_3 = 844
                        end
                      end
                    else
                      if _pc_3 <= 882 then
                        if _pc_3 <= 879 then
                          v2 = v5.GrowthPercent == 1
                          if v2 then
                            _pc_3 = 844
                          else
                            _pc_3 = 694
                          end
                        else
                          item = Atlas.Movement.RawHelper(v5.Pos)
                          Atlas.Config.planters.manual["planter" .. v6].lastfield = item
                          Atlas.Utils.SaveConfig()
                          name3 = true
                          if _c1_1(ctx, v5, v4, item) then
                            _pc_3 = 29
                          else
                            _pc_3 = 753
                          end
                        end
                      else
                        table.remove(_forStack_3)
                        _pc_3 = 170
                      end
                    end
                  else
                    if _pc_3 <= 911 then
                      if _pc_3 <= 904 then
                        if _pc_3 <= 895 then
                          if v5.GrowthPercent == 1 then
                            _pc_3 = 879
                          else
                            _pc_3 = 753
                          end
                        else
                          if v5["planter" .. v2].planter ~= "None" then
                            _pc_3 = 975
                          else
                            _pc_3 = 981
                          end
                        end
                      else
                        table.remove(_forStack_3)
                        if v7 ~= 3 or v22 ~= 1 then
                          _pc_3 = 949
                        else
                          _pc_3 = 972
                        end
                      end
                    else
                      if _pc_3 <= 923 then
                        if _pc_3 <= 921 then
                          v6.lastcycle = v22
                          Atlas.Utils.SaveConfig()
                          return true
                        else
                          if v5.harvestatpercentage or v5.harvestaftertime then
                            _pc_3 = 829
                          else
                            _pc_3 = 927
                          end
                        end
                      else
                        Atlas.UI.Notify("Auto Planters", "You must select a harvest condition")
                        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.enabled, false)
                        _pc_3 = 829
                      end
                    end
                  end
                else
                  if _pc_3 <= 988 then
                    if _pc_3 <= 975 then
                      if _pc_3 <= 972 then
                        if _pc_3 <= 949 then
                          if v7 ~= 3 then
                            _pc_3 = 923
                          else
                            _pc_3 = 921
                          end
                        else
                          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.planters.enabled, false)
                          Atlas.UI.Notify("Auto Planters", "You must select at least one planter\nfor cycle 1")
                          _pc_3 = 829
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        _lf.cur = _lf.cur + _lf.step
                        if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                          v2 = _lf.cur
                          _pc_3 = 904
                        else
                          _pc_3 = 911
                        end
                      end
                    else
                      if _pc_3 <= 983 then
                        if _pc_3 <= 981 then
                          v7 = v7 + 1
                          _pc_3 = 975
                        else
                          name3 = item.PotModel.Name
                          if item.GrowthPercent ~= 1 then
                            _pc_3 = 1048
                          else
                            _pc_3 = 3
                          end
                        end
                      else
                        name3 = nil
                        if Atlas.Config.planters.enabled then
                          _pc_3 = 137
                        else
                          _pc_3 = 721
                        end
                      end
                    end
                  else
                    if _pc_3 <= 995 then
                      if _pc_3 <= 993 then
                        if _pc_3 <= 992 then
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            i2 = _gv0
                            item2 = _gv1
                            _pc_3 = 1026
                          else
                            _pc_3 = 1007
                          end
                        else
                          v20[name2] = true
                          _pc_3 = 992
                        end
                      else
                        if v6.Field ~= Atlas.Movement.RawHelper(item2.Pos) then
                          _pc_3 = 992
                        else
                          _pc_3 = 1001
                        end
                      end
                    else
                      if _pc_3 <= 1003 then
                        if _pc_3 <= 1001 then
                          v20[name2] = true
                          _pc_3 = 992
                        else
                          if v6.Field then
                            _pc_3 = 995
                          else
                            _pc_3 = 993
                          end
                        end
                      else
                        table.remove(_forStack_3)
                        _pc_3 = 170
                      end
                    end
                  end
                end
              end
            else
              if _pc_3 <= 1154 then
                if _pc_3 <= 1082 then
                  if _pc_3 <= 1041 then
                    if _pc_3 <= 1026 then
                      if _pc_3 <= 1025 then
                        if _pc_3 <= 1009 then
                          if _c1_1(ctx, item2, name2, Atlas.Movement.RawHelper(item2.Pos)) then
                            _pc_3 = 1025
                          else
                            _pc_3 = 992
                          end
                        else
                          return true
                        end
                      else
                        if not item2.IsMine then
                          _pc_3 = 992
                        else
                          name2 = item2.PotModel.Name
                          if item2.GrowthPercent ~= 1 then
                            _pc_3 = 1003
                          else
                            _pc_3 = 1009
                          end
                        end
                      end
                    else
                      if _pc_3 <= 1040 then
                        if _pc_3 <= 1033 then
                          table.remove(_forStack_3)
                          _pc_3 = 721
                        else
                          return true
                        end
                      else
                        v5 = v6["cycle" .. v22]
                        v7 = 0
                        table.insert(_forStack_3, { kind = "num", cur = 1 - 1, lim = 3, step = 1 })
                        _pc_3 = 975
                      end
                    end
                  else
                    if _pc_3 <= 1059 then
                      if _pc_3 <= 1058 then
                        if _pc_3 <= 1048 then
                          v20[name3] = true
                          _pc_3 = 659
                        else
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k3 = _gv0
                            v9 = _gv1
                            _pc_3 = 1990
                          else
                            _pc_3 = 1143
                          end
                        end
                      else
                        name2 = v3.PotModel.Name
                        if v3.GrowthPercent ~= 1 then
                          _pc_3 = 1066
                        else
                          _pc_3 = 1096
                        end
                      end
                    else
                      if _pc_3 <= 1068 then
                        if _pc_3 <= 1066 then
                          v20[name2] = true
                          _pc_3 = 1104
                        else
                          table.remove(_forStack_3)
                          v1 = v1 - 528087369
                          _pc_3 = 170
                        end
                      else
                        if v6.Type ~= "Planter Nectar" then
                          _pc_3 = 170
                        else
                          _pc_3 = 1102
                        end
                      end
                    end
                  end
                else
                  if _pc_3 <= 1126 then
                    if _pc_3 <= 1102 then
                      if _pc_3 <= 1096 then
                        if _pc_3 <= 1094 then
                          return true
                        else
                          if _c1_1(ctx, v3, name2, v4) then
                            _pc_3 = 1094
                          else
                            _pc_3 = 1104
                          end
                        end
                      else
                        v13 = string.lower(v6.NectarType)
                        k, v3, v39 = ipairs(p2)
                        v1 = _toU32(v1 + _u1_8[1][_u1_8[2]])
                        table.insert(_forStack_3, _prepGenIter(k, v3, v39))
                        _pc_3 = 1104
                      end
                    else
                      if _pc_3 <= 1105 then
                        if _pc_3 <= 1104 then
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k = _gv0
                            v3 = _gv1
                            _pc_3 = 1105
                          else
                            _pc_3 = 1068
                          end
                        else
                          if not v3.IsMine then
                            _pc_3 = 1104
                          else
                            v4 = Atlas.Movement.RawHelper(v3.Pos)
                            if table.find(Atlas.State.PlanterData[v13], v4) then
                              _pc_3 = 1059
                            else
                              _pc_3 = 1104
                            end
                          end
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k4 = _gv0
                          _pc_3 = 1136
                        else
                          _pc_3 = 1505
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1143 then
                      if _pc_3 <= 1136 then
                        if _pc_3 <= 1127 then
                          _nectarPasses = _nectarPasses + 1
                          if _nectarPasses > 6 then
                            _pc_3 = 1997
                          else
                            v6 = {}
                            v2 = {}
                            item4 = v2
                            item4[1] = "Comforting"
                            item4[2] = "Motivating"
                            item4[3] = "Satisfying"
                            item4[4] = "Refreshing"
                            item4[5] = "Invigorating"
                            do local _i, _s, _c = ipairs(v2); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                            _pc_3 = 2023
                          end
                        else
                          if string.find(k4, "Planter", 1, true) then
                            _pc_3 = 1146
                          else
                            _pc_3 = 1126
                          end
                        end
                      else
                        table.remove(_forStack_3)
                        if v2 < 3 then
                          _pc_3 = 2024
                        else
                          _pc_3 = 1997
                        end
                      end
                    else
                      if _pc_3 <= 1150 then
                        if _pc_3 <= 1146 then
                          name2[k4] = true
                          _pc_3 = 1126
                        else
                          if Atlas.Config.planters.method ~= "Nectar" then
                            _pc_3 = 1527
                          else
                            _pc_3 = 1157
                          end
                        end
                      else
                        v = 1
                        _pc_3 = 1502
                      end
                    end
                  end
                end
              else
                if _pc_3 <= 1228 then
                  if _pc_3 <= 1191 then
                    if _pc_3 <= 1176 then
                      if _pc_3 <= 1167 then
                        if _pc_3 <= 1157 then
                          _nectarPasses = 0
                          v12 = Atlas.Config.planters.nectar
                          v13 = type(v12.allowedplanters) == "table" and v12.allowedplanters or {}
                          _pc_3 = 1127
                        else
                          v2 = v2 + 1
                          _pc_3 = 1058
                        end
                      else
                        v1 = _toU32(v1 + 1577208823)
                        _pc_3 = 1216
                      end
                    else
                      if _pc_3 <= 1186 then
                        if _pc_3 <= 1181 then
                          v6 = item["planter" .. v2]
                          v4 = v6.planter
                          if v4 ~= "None" then
                            _pc_3 = 1202
                          else
                            _pc_3 = 1216
                          end
                        else
                          item = i["cycle" .. v22]
                          if item then
                            _pc_3 = 1276
                          else
                            _pc_3 = 1197
                          end
                        end
                      else
                        name = v6.field
                        v1 = _toU32(v1 + 0 --[[vm_key_Dp]])
                        do local _i, _s, _c = ipairs(p2); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                        _pc_3 = 1271
                      end
                    end
                  else
                    if _pc_3 <= 1206 then
                      if _pc_3 <= 1202 then
                        if _pc_3 <= 1197 then
                          item = i["cycle" .. i.lastcycle]
                          _pc_3 = 1276
                        else
                          if name2[_c1_6(v4)] and not _c1_2(p2, v4) then
                            _pc_3 = 1191
                          else
                            _pc_3 = 1216
                          end
                        end
                      else
                        v = v26.IsMine
                        if v and Atlas.Movement.RawHelper(v26.Pos) == name then
                          _pc_3 = 1279
                        else
                          _pc_3 = 1271
                        end
                      end
                    else
                      if _pc_3 <= 1219 then
                        if _pc_3 <= 1216 then
                          local _lf = _forStack_3[#_forStack_3]
                          _lf.cur = _lf.cur + _lf.step
                          if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                            v2 = _lf.cur
                            _pc_3 = 1181
                          else
                            _pc_3 = 1228
                          end
                        else
                          v2 = _c1_4(ctx, v4, name)
                          if ctx.cancelled then
                            _pc_3 = 1253
                          else
                            _pc_3 = 1270
                          end
                        end
                      else
                        table.remove(_forStack_3)
                        _pc_3 = 1997
                      end
                    end
                  end
                else
                  if _pc_3 <= 1255 then
                    if _pc_3 <= 1242 then
                      if _pc_3 <= 1234 then
                        if _pc_3 <= 1231 then
                          i = Atlas.Config.planters.cycles
                          if v22 then
                            _pc_3 = 1186
                          else
                            _pc_3 = 1197
                          end
                        else
                          table.remove(_forStack_3)
                          if v2 then
                            _pc_3 = 1176
                          else
                            _pc_3 = 1219
                          end
                        end
                      else
                        i.started = os.time()
                        Atlas.Utils.SaveConfig()
                        p2 = _c1_5()
                        if p2 then
                          _pc_3 = 1176
                        else
                          _pc_3 = 1269
                        end
                      end
                    else
                      if _pc_3 <= 1254 then
                        if _pc_3 <= 1253 then
                          return true
                        else
                          if v22 then
                            _pc_3 = 1255
                          else
                            _pc_3 = 1242
                          end
                        end
                      else
                        i.lastcycle = v22
                        _pc_3 = 1242
                      end
                    end
                  else
                    if _pc_3 <= 1271 then
                      if _pc_3 <= 1270 then
                        if _pc_3 <= 1269 then
                          return
                        else
                          if v2 then
                            _pc_3 = 1254
                          else
                            _pc_3 = 1176
                          end
                        end
                      else
                        v2 = nil
                        _pc_3 = 1272
                      end
                    else
                      if _pc_3 <= 1272 then
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k14 = _gv0
                          v26 = _gv1
                          _pc_3 = 1206
                        else
                          _pc_3 = 1234
                        end
                      else
                        table.insert(_forStack_3, { kind = "num", cur = 1 - 1, lim = 3, step = 1 })
                        _pc_3 = 1216
                      end
                    end
                  end
                end
              end
            end
          end
        else
          if _pc_3 <= 1760 then
            if _pc_3 <= 1573 then
              if _pc_3 <= 1418 then
                if _pc_3 <= 1335 then
                  if _pc_3 <= 1320 then
                    if _pc_3 <= 1304 then
                      if _pc_3 <= 1287 then
                        if _pc_3 <= 1279 then
                          v2 = true
                          _pc_3 = 1234
                        else
                          if Atlas.Config.planters.method ~= "Manual" then
                            _pc_3 = 1997
                          else
                            _pc_3 = 1385
                          end
                        end
                      else
                        name = v6.field1
                        v2 = v6.lastfield == v6.field1
                        if v2 and v6.field2 ~= "None" then
                          _pc_3 = 1315
                        else
                          _pc_3 = 1362
                        end
                      end
                    else
                      if _pc_3 <= 1318 then
                        if _pc_3 <= 1315 then
                          name = v6.field2
                          _pc_3 = 1321
                        else
                          v2 = nil
                          _pc_3 = 1320
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k15 = _gv0
                          v27 = _gv1
                          _pc_3 = 1327
                        else
                          _pc_3 = 1342
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1329 then
                      if _pc_3 <= 1327 then
                        if _pc_3 <= 1321 then
                          do local _i, _s, _c = ipairs(p2); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                          _pc_3 = 1318
                        else
                          v = v27.IsMine
                          if v and Atlas.Movement.RawHelper(v27.Pos) == name then
                            _pc_3 = 1345
                          else
                            _pc_3 = 1318
                          end
                        end
                      else
                        p2 = _c1_5()
                        if p2 then
                          _pc_3 = 1390
                        else
                          _pc_3 = 1333
                        end
                      end
                    else
                      if _pc_3 <= 1333 then
                        if _pc_3 <= 1332 then
                          return true
                        else
                          return
                        end
                      else
                        _c1_4(ctx, v4, name)
                        if ctx.cancelled then
                          _pc_3 = 1332
                        else
                          _pc_3 = 1329
                        end
                      end
                    end
                  end
                else
                  if _pc_3 <= 1377 then
                    if _pc_3 <= 1359 then
                      if _pc_3 <= 1345 then
                        if _pc_3 <= 1342 then
                          table.remove(_forStack_3)
                          if v2 then
                            _pc_3 = 1390
                          else
                            _pc_3 = 1335
                          end
                        else
                          v2 = true
                          _pc_3 = 1342
                        end
                      else
                        name = v6.field3
                        _pc_3 = 1321
                      end
                    else
                      if _pc_3 <= 1372 then
                        if _pc_3 <= 1362 then
                          v2 = v6.lastfield == v6.field2
                          if v2 and v6.field3 ~= "None" then
                            _pc_3 = 1359
                          else
                            _pc_3 = 1372
                          end
                        else
                          if v6.lastfield ~= v6.field3 or not (v6.field4 ~= "None") then
                            _pc_3 = 1321
                          else
                            _pc_3 = 1377
                          end
                        end
                      else
                        name = v6.field4
                        _pc_3 = 1321
                      end
                    end
                  else
                    if _pc_3 <= 1394 then
                      if _pc_3 <= 1390 then
                        if _pc_3 <= 1385 then
                          table.insert(_forStack_3, { kind = "num", cur = 1 - 1, lim = 3, step = 1 })
                          _pc_3 = 1390
                        else
                          local _lf = _forStack_3[#_forStack_3]
                          _lf.cur = _lf.cur + _lf.step
                          if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                            v2 = _lf.cur
                            _pc_3 = 1394
                          else
                            _pc_3 = 1406
                          end
                        end
                      else
                        v6 = Atlas.Config.planters.manual["planter" .. v2]
                        v4 = v6.planter
                        if v6.plant and (name2[_c1_6(v4)] and not _c1_2(p2, v4)) then
                          _pc_3 = 1304
                        else
                          _pc_3 = 1390
                        end
                      end
                    else
                      if _pc_3 <= 1410 then
                        if _pc_3 <= 1406 then
                          table.remove(_forStack_3)
                          _pc_3 = 1997
                        else
                          v2, v, v4 = ipairs(p2)
                          name = 0
                          table.insert(_forStack_3, _prepGenIter(v2, v, v4))
                          _pc_3 = 1492
                        end
                      else
                        name = name + 1
                        _pc_3 = 1492
                      end
                    end
                  end
                end
              else
                if _pc_3 <= 1505 then
                  if _pc_3 <= 1467 then
                    if _pc_3 <= 1439 then
                      if _pc_3 <= 1422 then
                        if _pc_3 <= 1420 then
                          if v21.IsMine and table.find(Atlas.State.PlanterData[v7], Atlas.Movement.RawHelper(v21.Pos)) then
                            _pc_3 = 1418
                          else
                            _pc_3 = 1492
                          end
                        else
                          table.remove(_forStack_3)
                          v2 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, item4 .. " Nectar")
                          if v2 then
                            _pc_3 = 1484
                          else
                            _pc_3 = 1439
                          end
                        end
                      else
                        v2 = 0
                        _pc_3 = 1482
                      end
                    else
                      if _pc_3 <= 1459 then
                        if _pc_3 <= 1442 then
                          table.insert(v6, { name = v7, nectar = v2, p = v12[v7 .. "p"] })
                          _pc_3 = 2023
                        else
                          v2 = v2.Bar.Size.Y.Scale * 24
                          _pc_3 = 2158
                        end
                      else
                        v = name == 1
                        if v and v2 < v12[v7 .. "min"] then
                          _pc_3 = 1469
                        else
                          _pc_3 = 2023
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1484 then
                      if _pc_3 <= 1482 then
                        if _pc_3 <= 1469 then
                          table.insert(v6, { name = v7, nectar = v2, p = v12[v7 .. "p"] })
                          if v2 < v12[v7 .. "min"] then
                            _pc_3 = 1442
                          else
                            _pc_3 = 2023
                          end
                        else
                          v = name == 0
                          if v then
                            _pc_3 = 1469
                          else
                            _pc_3 = 1467
                          end
                        end
                      else
                        v2 = v2.Obj:FindFirstChild("BG")
                        _pc_3 = 2154
                      end
                    else
                      if _pc_3 <= 1502 then
                        if _pc_3 <= 1492 then
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k10 = _gv0
                            v21 = _gv1
                            _pc_3 = 1420
                          else
                            _pc_3 = 1422
                          end
                        else
                          _u1_7[1][_u1_7[2]] = v2 + v
                          return
                        end
                      else
                        table.remove(_forStack_3)
                        if Atlas.Config.autoquest.enabled and Atlas.Config.autoquest.planters and Atlas.State.Quests.planters[1] then
                          _pc_3 = 2001
                        else
                          _pc_3 = 1509
                        end
                      end
                    end
                  end
                else
                  if _pc_3 <= 1556 then
                    if _pc_3 <= 1527 then
                      if _pc_3 <= 1512 then
                        if _pc_3 <= 1509 then
                          if Atlas.Config.planters.enabled then
                            _pc_3 = 1150
                          else
                            _pc_3 = 1997
                          end
                        else
                          v7 = string.lower(item4)
                          if v12[v7] then
                            _pc_3 = 1410
                          else
                            _pc_3 = 2023
                          end
                        end
                      else
                        local _myPlanterCount = 0
                        for _, _pl in ipairs(p2) do
                          if _pl and _pl.IsMine then _myPlanterCount = _myPlanterCount + 1 end
                        end
                        if Atlas.Config.planters.method ~= "Cycles" or not (v22 or _myPlanterCount < 3) then
                          _pc_3 = 1287
                        else
                          _pc_3 = 1231
                        end
                      end
                    else
                      if _pc_3 <= 1547 then
                        if _pc_3 <= 1543 then
                          table.remove(_forStack_3)
                          _pc_3 = 1127
                        else
                          item = item5.name
                          v2, v, v4 = ipairs(Atlas.State.PlanterData[item])
                          v7 = 0
                          name = nil
                          i = nil
                          table.insert(_forStack_3, _prepGenIter(v2, v, v4))
                          _pc_3 = 1653
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          i5 = _gv0
                          item5 = _gv1
                          _pc_3 = 1547
                        else
                          table.remove(_forStack_3)
                          _pc_3 = 1997
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1570 then
                      if _pc_3 <= 1563 then
                        if _pc_3 <= 1557 then
                          do local _i, _s, _c = ipairs(p2); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                          _pc_3 = 1654
                        else
                          v2 = _c1_4(ctx, name, i, item)
                          if ctx.cancelled then
                            _pc_3 = 1570
                          else
                            _pc_3 = 1571
                          end
                        end
                      else
                        return true
                      end
                    else
                      if _pc_3 <= 1572 then
                        if _pc_3 <= 1571 then
                          if v2 then
                            _pc_3 = 1573
                          else
                            _pc_3 = 1556
                          end
                        else
                          return
                        end
                      else
                        p2 = _c1_5()
                        if p2 then
                          _pc_3 = 1543
                        else
                          _pc_3 = 1572
                        end
                      end
                    end
                  end
                end
              end
            else
              if _pc_3 <= 1661 then
                if _pc_3 <= 1615 then
                  if _pc_3 <= 1594 then
                    if _pc_3 <= 1585 then
                      if _pc_3 <= 1582 then
                        if _pc_3 <= 1579 then
                          table.remove(_forStack_3)
                          v = not v2
                          if v2 then
                            _pc_3 = 1599
                          else
                            _pc_3 = 1604
                          end
                        else
                          v2 = v12.blacklistedfields
                          v = not v2
                          if v2 then
                            _pc_3 = 1641
                          else
                            _pc_3 = 1633
                          end
                        end
                      else
                        table.remove(_forStack_3)
                        _pc_3 = 1653
                      end
                    else
                      if _pc_3 <= 1590 then
                        if _pc_3 <= 1587 then
                          v4 = v25.DisplayName
                          if v13[v4] and name2[k13] and not _c1_2(p2, v4) then
                            _pc_3 = 1606
                          else
                            _pc_3 = 1594
                          end
                        else
                          v = v12[item .. "lastfield"] ~= v23
                          _pc_3 = 2155
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k13 = _gv0
                          v25 = _gv1
                          _pc_3 = 1587
                        else
                          _pc_3 = 1585
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1604 then
                      if _pc_3 <= 1600 then
                        if _pc_3 <= 1599 then
                          if v then
                            _pc_3 = 1582
                          else
                            _pc_3 = 1653
                          end
                        else
                          if v7 < v2 + v then
                            _pc_3 = 1615
                          else
                            _pc_3 = 1594
                          end
                        end
                      else
                        v = v12.ignorefielddeg
                        if v then
                          _pc_3 = 1582
                        else
                          _pc_3 = 1590
                        end
                      end
                    else
                      if _pc_3 <= 1609 then
                        if _pc_3 <= 1606 then
                          v2 = v25.NectarTypes[item]
                          if v2 then
                            _pc_3 = 1609
                          else
                            _pc_3 = 1617
                          end
                        else
                          v = v25.GrowthFields[v23]
                          if v then
                            _pc_3 = 1600
                          else
                            _pc_3 = 1627
                          end
                        end
                      else
                        v7 = v2 + v
                        name = v4
                        i = v23
                        _pc_3 = 1594
                      end
                    end
                  end
                else
                  if _pc_3 <= 1641 then
                    if _pc_3 <= 1630 then
                      if _pc_3 <= 1627 then
                        if _pc_3 <= 1617 then
                          v2 = 0
                          _pc_3 = 1609
                        else
                          v = 0
                          _pc_3 = 1600
                        end
                      else
                        v2 = true
                        _pc_3 = 1579
                      end
                    else
                      if _pc_3 <= 1634 then
                        if _pc_3 <= 1633 then
                          if v then
                            _pc_3 = 1634
                          else
                            _pc_3 = 1653
                          end
                        else
                          do local _i, _s, _c = pairs(Atlas.State.PlanterData.planters); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                          _pc_3 = 1594
                        end
                      else
                        if not v12.blacklistedfields[v23] then
                          _pc_3 = 1634
                        else
                          _pc_3 = 1653
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1653 then
                      if _pc_3 <= 1650 then
                        if _pc_3 <= 1645 then
                          v = v24.IsMine
                          if v and Atlas.Movement.RawHelper(v24.Pos) == v23 then
                            _pc_3 = 1630
                          else
                            _pc_3 = 1654
                          end
                        else
                          table.remove(_forStack_3)
                          if name then
                            _pc_3 = 1563
                          else
                            _pc_3 = 1556
                          end
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k11 = _gv0
                          v23 = _gv1
                          _pc_3 = 1661
                        else
                          _pc_3 = 1650
                        end
                      end
                    else
                      if _pc_3 <= 1656 then
                        if _pc_3 <= 1654 then
                          v2 = nil
                          _pc_3 = 1656
                        else
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k12 = _gv0
                            v24 = _gv1
                            _pc_3 = 1645
                          else
                            _pc_3 = 1579
                          end
                        end
                      else
                        if Atlas.State.FieldTokens[v23] and not NON_PLANTABLE_FIELDS[v23] then
                          _pc_3 = 1557
                        else
                          _pc_3 = 1653
                        end
                      end
                    end
                  end
                end
              else
                if _pc_3 <= 1716 then
                  if _pc_3 <= 1699 then
                    if _pc_3 <= 1678 then
                      if _pc_3 <= 1672 then
                        if _pc_3 <= 1670 then
                          v = Atlas.State.PlanterData.items[item3.Item]
                          if v then
                            _pc_3 = 1906
                          else
                            _pc_3 = 1971
                          end
                        else
                          v4 = item3.Planter
                          if v4 then
                            _pc_3 = 1884
                          else
                            _pc_3 = 1881
                          end
                        end
                      else
                        v5 = string.lower(item3.NectarType)
                        v = Atlas.State.PlanterData[v5]
                        item = item3.Progress[3] - item3.Progress[2]
                        k6, v11, v58 = ipairs(p2)
                        v17 = 0
                        table.insert(_forStack_3, _prepGenIter(k6, v11, v58))
                        _pc_3 = 1781
                      end
                    else
                      if _pc_3 <= 1682 then
                        if _pc_3 <= 1680 then
                          table.remove(_forStack_3)
                          if v2 then
                            _pc_3 = 1801
                          else
                            _pc_3 = 1682
                          end
                        else
                          do local _i, _s, _c = pairs(Atlas.State.PlanterData.planters); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                          _pc_3 = 1699
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k9 = _gv0
                          v19 = _gv1
                          _pc_3 = 1728
                        else
                          _pc_3 = 1700
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1705 then
                      if _pc_3 <= 1702 then
                        if _pc_3 <= 1700 then
                          table.remove(_forStack_3)
                          _pc_3 = 1801
                        else
                          v2 = v19.NectarTypes[v5]
                          if v2 then
                            _pc_3 = 1713
                          else
                            _pc_3 = 1705
                          end
                        end
                      else
                        v2 = 0
                        _pc_3 = 1713
                      end
                    else
                      if _pc_3 <= 1713 then
                        if _pc_3 <= 1710 then
                          if v12 < v2 + v4 then
                            _pc_3 = 1723
                          else
                            _pc_3 = 1699
                          end
                        else
                          v4 = v19.GrowthFields[v16]
                          if v4 then
                            _pc_3 = 1710
                          else
                            _pc_3 = 1716
                          end
                        end
                      else
                        v4 = 0
                        _pc_3 = 1710
                      end
                    end
                  end
                else
                  if _pc_3 <= 1735 then
                    if _pc_3 <= 1731 then
                      if _pc_3 <= 1728 then
                        if _pc_3 <= 1723 then
                          v12 = v2 + v4
                          v14 = i
                          v15 = v16
                          _pc_3 = 1699
                        else
                          i = v19.DisplayName
                          if v6[i] and (name2[k9] and not _c1_2(p2, i)) then
                            _pc_3 = 1702
                          else
                            _pc_3 = 1699
                          end
                        end
                      else
                        v2 = nil
                        _pc_3 = 1732
                      end
                    else
                      if _pc_3 <= 1733 then
                        if _pc_3 <= 1732 then
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k8 = _gv0
                            v18 = _gv1
                            _pc_3 = 1733
                          else
                            _pc_3 = 1680
                          end
                        else
                          v4 = v18.IsMine
                          if v4 and Atlas.Movement.RawHelper(v18.Pos) == v16 then
                            _pc_3 = 1742
                          else
                            _pc_3 = 1731
                          end
                        end
                      else
                        do local _i, _s, _c = ipairs(p2); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                        _pc_3 = 1731
                      end
                    end
                  else
                    if _pc_3 <= 1748 then
                      if _pc_3 <= 1745 then
                        if _pc_3 <= 1742 then
                          v2 = true
                          _pc_3 = 1680
                        else
                          if Atlas.State.FieldTokens[v16] and not NON_PLANTABLE_FIELDS[v16] then
                            _pc_3 = 1735
                          else
                            _pc_3 = 1801
                          end
                        end
                      else
                        table.remove(_forStack_3)
                        _pc_3 = 1788
                      end
                    else
                      if _pc_3 <= 1751 then
                        v2 = 0
                        _pc_3 = 1779
                      else
                        v12 = _c1_4(ctx, v14, v15, item3.Title .. ": " .. item3.NectarType)
                        if ctx.cancelled then
                          _pc_3 = 1768
                        else
                          _pc_3 = 1778
                        end
                      end
                    end
                  end
                end
              end
            end
          else
            if _pc_3 <= 1950 then
              if _pc_3 <= 1845 then
                if _pc_3 <= 1801 then
                  if _pc_3 <= 1779 then
                    if _pc_3 <= 1774 then
                      if _pc_3 <= 1769 then
                        if _pc_3 <= 1768 then
                          return true
                        else
                          table.remove(_forStack_3)
                          if v14 then
                            _pc_3 = 1760
                          else
                            _pc_3 = 1971
                          end
                        end
                      else
                        p2 = _c1_5()
                        if p2 then
                          _pc_3 = 1788
                        else
                          _pc_3 = 1777
                        end
                      end
                    else
                      if _pc_3 <= 1778 then
                        if _pc_3 <= 1777 then
                          return
                        else
                          if v12 then
                            _pc_3 = 1774
                          else
                            _pc_3 = 1788
                          end
                        end
                      else
                        v17 = v17 + v2
                        _pc_3 = 1781
                      end
                    end
                  else
                    if _pc_3 <= 1786 then
                      if _pc_3 <= 1782 then
                        if _pc_3 <= 1781 then
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k6 = _gv0
                            v11 = _gv1
                            _pc_3 = 1791
                          else
                            _pc_3 = 1748
                          end
                        else
                          v2 = Atlas.State.PlanterData[v11.Type]
                          if v2 then
                            _pc_3 = 1779
                          else
                            _pc_3 = 1751
                          end
                        end
                      else
                        k7, v16, v61 = ipairs(v)
                        v12 = 0
                        v14 = nil
                        v15 = nil
                        table.insert(_forStack_3, _prepGenIter(k7, v16, v61))
                        _pc_3 = 1801
                      end
                    else
                      if _pc_3 <= 1791 then
                        if _pc_3 <= 1788 then
                          if v17 * 3600 < item then
                            _pc_3 = 1786
                          else
                            _pc_3 = 1971
                          end
                        else
                          if table.find(v, Atlas.Movement.RawHelper(v11.Pos)) then
                            _pc_3 = 1782
                          else
                            _pc_3 = 1781
                          end
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k7 = _gv0
                          v16 = _gv1
                          _pc_3 = 1745
                        else
                          _pc_3 = 1769
                        end
                      end
                    end
                  end
                else
                  if _pc_3 <= 1831 then
                    if _pc_3 <= 1815 then
                      if _pc_3 <= 1811 then
                        if _pc_3 <= 1809 then
                          v7 = name2[v15]
                          if v7 and not _c1_2(p2, v4) then
                            _pc_3 = 1833
                          else
                            _pc_3 = 1971
                          end
                        else
                          v7 = v6[v4]
                          if v7 then
                            _pc_3 = 1809
                          else
                            _pc_3 = 1971
                          end
                        end
                      else
                        v12, v13 = _c1_3(p2, v2, v15, v6, name2)
                        v4 = v12
                        v5 = v13
                        if v4 then
                          _pc_3 = 1862
                        else
                          _pc_3 = 1971
                        end
                      end
                    else
                      if _pc_3 <= 1830 then
                        if _pc_3 <= 1823 then
                          v2 = { item3.Field }
                          _pc_3 = 1815
                        else
                          if v2 then
                            _pc_3 = 1831
                          else
                            _pc_3 = 1863
                          end
                        end
                      else
                        v2 = item3.Field
                        if v2 then
                          _pc_3 = 1823
                        else
                          _pc_3 = 1815
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1840 then
                      if _pc_3 <= 1834 then
                        if _pc_3 <= 1833 then
                          if v15 then
                            _pc_3 = 1834
                          else
                            _pc_3 = 1864
                          end
                        else
                          v5 = item3.Field
                          v2 = not v4
                          if v4 then
                            _pc_3 = 1867
                          else
                            _pc_3 = 1830
                          end
                        end
                      else
                        return
                      end
                    else
                      if _pc_3 <= 1842 then
                        if _pc_3 <= 1841 then
                          if v12 then
                            _pc_3 = 1842
                          else
                            _pc_3 = 1858
                          end
                        else
                          p2 = _c1_5()
                          if p2 then
                            _pc_3 = 1858
                          else
                            _pc_3 = 1840
                          end
                        end
                      else
                        v1 = _toU32(v1 + _u1_8[1][_u1_8[2]])
                        v12 = _c1_4(ctx, v4, v5, item3.Title .. ": Tokens")
                        if ctx.cancelled then
                          _pc_3 = 1860
                        else
                          _pc_3 = 1841
                        end
                      end
                    end
                  end
                end
              else
                if _pc_3 <= 1906 then
                  if _pc_3 <= 1867 then
                    if _pc_3 <= 1862 then
                      if _pc_3 <= 1860 then
                        if _pc_3 <= 1858 then
                          v1 = v1 - 528087369
                          _pc_3 = 1971
                        else
                          return true
                        end
                      else
                        if v5 then
                          _pc_3 = 1845
                        else
                          _pc_3 = 1971
                        end
                      end
                    else
                      if _pc_3 <= 1864 then
                        if _pc_3 <= 1863 then
                          if v4 then
                            _pc_3 = 1862
                          else
                            _pc_3 = 1971
                          end
                        else
                          v4 = v15
                          _pc_3 = 1834
                        end
                      else
                        if not v5 then
                          _pc_3 = 1831
                        else
                          _pc_3 = 1863
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1881 then
                      if _pc_3 <= 1870 then
                        if _pc_3 <= 1869 then
                          if v7 then
                            _pc_3 = 1833
                          else
                            _pc_3 = 1971
                          end
                        else
                          v7 = not v15
                          if v15 then
                            _pc_3 = 1811
                          else
                            _pc_3 = 1869
                          end
                        end
                      else
                        v15 = v4
                        _pc_3 = 1870
                      end
                    else
                      if _pc_3 <= 1888 then
                        if _pc_3 <= 1884 then
                          v15 = _c1_6(v4)
                          _pc_3 = 1870
                        else
                          if item3.Type ~= "Planter Nectar" then
                            _pc_3 = 1971
                          else
                            _pc_3 = 1678
                          end
                        end
                      else
                        k5, v10, v55 = ipairs(v)
                        name = nil
                        i = nil
                        table.insert(_forStack_3, _prepGenIter(k5, v10, v55))
                        _pc_3 = 1923
                      end
                    end
                  end
                else
                  if _pc_3 <= 1929 then
                    if _pc_3 <= 1924 then
                      if _pc_3 <= 1923 then
                        if _pc_3 <= 1912 then
                          if v7 then
                            _pc_3 = 1953
                          else
                            _pc_3 = 1923
                          end
                        else
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k5 = _gv0
                            v10 = _gv1
                            _pc_3 = 1950
                          else
                            _pc_3 = 1948
                          end
                        end
                      else
                        return
                      end
                    else
                      if _pc_3 <= 1926 then
                        if _pc_3 <= 1925 then
                          if v12 then
                            _pc_3 = 1926
                          else
                            _pc_3 = 1971
                          end
                        else
                          p2 = _c1_5()
                          if p2 then
                            _pc_3 = 1971
                          else
                            _pc_3 = 1924
                          end
                        end
                      else
                        v12 = _c1_4(ctx, name, i, item3.Title .. ": " .. item3.Item)
                        if ctx.cancelled then
                          _pc_3 = 1947
                        else
                          _pc_3 = 1925
                        end
                      end
                    end
                  else
                    if _pc_3 <= 1947 then
                      if _pc_3 <= 1944 then
                        if _pc_3 <= 1941 then
                          v7 = name2[v10.Name]
                          if v7 and not _c1_2(p2, v10.DisplayName) then
                            _pc_3 = 1953
                          else
                            _pc_3 = 1923
                          end
                        else
                          v7 = v6[v10.DisplayName]
                          if v7 then
                            _pc_3 = 1941
                          else
                            _pc_3 = 1923
                          end
                        end
                      else
                        return true
                      end
                    else
                      if _pc_3 <= 1948 then
                        table.remove(_forStack_3)
                        if name then
                          _pc_3 = 1929
                        else
                          _pc_3 = 1971
                        end
                      else
                        v2 = v10.DisplayName
                        v7 = not v2
                        if v2 then
                          _pc_3 = 1944
                        else
                          _pc_3 = 1912
                        end
                      end
                    end
                  end
                end
              end
            else
              if _pc_3 <= 2106 then
                if _pc_3 <= 2026 then
                  if _pc_3 <= 1990 then
                    if _pc_3 <= 1965 then
                      if _pc_3 <= 1961 then
                        if _pc_3 <= 1953 then
                          v2, v = _c1_3(p2, v10.Fields, v10.Name, v6, name2)
                          name = v2
                          i = v
                          if name then
                            _pc_3 = 1948
                          else
                            _pc_3 = 1923
                          end
                        else
                          if item3.Type ~= "Planter Tokens" then
                            _pc_3 = 1888
                          else
                            _pc_3 = 1672
                          end
                        end
                      else
                        table.remove(_forStack_3)
                        _pc_3 = 1509
                      end
                    else
                      if _pc_3 <= 1972 then
                        if _pc_3 <= 1971 then
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            i3 = _gv0
                            item3 = _gv1
                            _pc_3 = 1972
                          else
                            _pc_3 = 1965
                          end
                        else
                          if item3.Type ~= "Planter Items" then
                            _pc_3 = 1961
                          else
                            _pc_3 = 1670
                          end
                        end
                      else
                        if v9.IsMine then
                          _pc_3 = 1167
                        else
                          _pc_3 = 1058
                        end
                      end
                    end
                  else
                    if _pc_3 <= 2001 then
                      if _pc_3 <= 1997 then
                        if _pc_3 <= 1992 then
                          v = 300
                          _pc_3 = 1502
                        else
                          v2 = os.clock()
                          if name3 then
                            _pc_3 = 1154
                          else
                            _pc_3 = 1992
                          end
                        end
                      else
                        v6 = type(Atlas.Config.autoquest.allowedplanters) == "table" and Atlas.Config.autoquest.allowedplanters or {}
                        do local _i, _s, _c = ipairs(Atlas.State.Quests.planters); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                        _pc_3 = 1971
                      end
                    else
                      if _pc_3 <= 2024 then
                        if _pc_3 <= 2023 then
                          local _lf = _forStack_3[#_forStack_3]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            i4 = _gv0
                            item4 = _gv1
                            _pc_3 = 1512
                          else
                            _pc_3 = 2026
                          end
                        else
                          name2 = {}
                          local _ownedEggs = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Totals", "Purchases", "Eggs" })
                          do local _i, _s, _c = pairs(type(_ownedEggs) == "table" and _ownedEggs or {}); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                          _pc_3 = 1126
                        end
                      else
                        table.remove(_forStack_3)
                        v = (function(_c2_1)
                          return function(p1, p2)
                            local v1, v2
                            if p1.nectar < p2.nectar then
                              v1 = 1
                              v2 = 0
                            else
                              v1 = 0
                              v2 = 1
                            end
                            if p1.nectar < _c2_1[p1.name .. "min"] then
                              if p1.p < p2.p then
                                v1 = v1 + 1
                              else
                                v2 = v2 + 1
                              end
                              v1 = v1 + 2
                            end
                            if p2.nectar < _c2_1[p2.name .. "min"] then
                              if p1.p < p2.p then
                                v1 = v1 + 1
                              else
                                v2 = v2 + 1
                              end
                              v2 = v2 + 2
                            end
                            return v1 > v2
                          end
                        end)(v12)
                        table.sort(v6, v)
                        do local _i, _s, _c = ipairs(v6); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                        _pc_3 = 1556
                      end
                    end
                  end
                else
                  if _pc_3 <= 2074 then
                    if _pc_3 <= 2056 then
                      if _pc_3 <= 2054 then
                        if _pc_3 <= 2049 then
                          v22 = v6.lastcycle + 1
                          if v22 then
                            _pc_3 = 1041
                          else
                            _pc_3 = 829
                          end
                        else
                          if v6.lastcycle ~= 5 then
                            _pc_3 = 2049
                          else
                            _pc_3 = 728
                          end
                        end
                      else
                        v2 = v7.GrowthPercent == 1
                        if v2 then
                          _pc_3 = 2072
                        else
                          _pc_3 = 2125
                        end
                      end
                    else
                      if _pc_3 <= 2072 then
                        if _pc_3 <= 2065 then
                          if table.find(Atlas.State.PlanterData[v8], v4) then
                            _pc_3 = 2099
                          else
                            _pc_3 = 2105
                          end
                        else
                          name3 = true
                          if v2 then
                            _pc_3 = 2107
                          else
                            _pc_3 = 280
                          end
                        end
                      else
                        return true
                      end
                    end
                  else
                    if _pc_3 <= 2099 then
                      if _pc_3 <= 2092 then
                        if _pc_3 <= 2075 then
                          item[v6 .. "lastfield"] = v4
                          Atlas.Utils.SaveConfig()
                          _pc_3 = 2092
                        else
                          name3 = true
                          if _c1_1(ctx, v7, name, v4) then
                            _pc_3 = 2074
                          else
                            _pc_3 = 280
                          end
                        end
                      else
                        v6 = v8
                        _pc_3 = 2102
                      end
                    else
                      if _pc_3 <= 2105 then
                        if _pc_3 <= 2102 then
                          table.remove(_forStack_3)
                          if v6 then
                            _pc_3 = 2075
                          else
                            _pc_3 = 2092
                          end
                        else
                          v6 = nil
                          _pc_3 = 2106
                        end
                      else
                        local _lf = _forStack_3[#_forStack_3]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k2 = _gv0
                          v8 = _gv1
                          _pc_3 = 2065
                        else
                          _pc_3 = 2102
                        end
                      end
                    end
                  end
                end
              else
                if _pc_3 <= 2147 then
                  if _pc_3 <= 2135 then
                    if _pc_3 <= 2120 then
                      if _pc_3 <= 2119 then
                        if _pc_3 <= 2107 then
                          v4 = Atlas.Movement.RawHelper(v7.Pos)
                          v2 = {}
                          v8 = v2
                          v8[1] = "comforting"
                          v8[2] = "motivating"
                          v8[3] = "satisfying"
                          v8[4] = "refreshing"
                          v8[5] = "invigorating"
                          do local _i, _s, _c = ipairs(v2); table.insert(_forStack_3, _prepGenIter(_i, _s, _c)) end
                          _pc_3 = 2105
                        else
                          if v2 then
                            _pc_3 = 180
                          else
                            _pc_3 = 280
                          end
                        end
                      else
                        v2 = v7.GrowthPercent * 100 >= item.harvestat
                        _pc_3 = 2156
                      end
                    else
                      if _pc_3 <= 2133 then
                        if _pc_3 <= 2125 then
                          v2 = item.harvestatpercentage
                          if v2 then
                            _pc_3 = 2120
                          else
                            _pc_3 = 2133
                          end
                        else
                          v2 = item.harvestaftertime
                          if v2 then
                            _pc_3 = 2135
                          else
                            _pc_3 = 2072
                          end
                        end
                      else
                        v2 = v7.GrowthPercent * Atlas.Modules.PlanterTypes[v7.Type].MaxGrowth / 3600 >= item.timetoharvest
                        _pc_3 = 2072
                      end
                    end
                  else
                    if _pc_3 <= 2144 then
                      if _pc_3 <= 2143 then
                        if _pc_3 <= 2142 then
                          if v6.Type ~= "Planter Items" then
                            _pc_3 = 852
                          else
                            _pc_3 = 621
                          end
                        else
                          if v2 then
                            _pc_3 = 120
                          else
                            _pc_3 = 83
                          end
                        end
                      else
                        if v2 and os.time() - name.started > i.timetoharvest * 3600 then
                          _pc_3 = 120
                        else
                          _pc_3 = 99
                        end
                      end
                    else
                      if _pc_3 <= 2146 then
                        if _pc_3 <= 2145 then
                          if v2 then
                            _pc_3 = 2056
                          else
                            _pc_3 = 175
                          end
                        else
                          if v2 then
                            _pc_3 = 171
                          else
                            _pc_3 = 175
                          end
                        end
                      else
                        if v2 then
                          _pc_3 = 188
                        else
                          _pc_3 = 190
                        end
                      end
                    end
                  end
                else
                  if _pc_3 <= 2153 then
                    if _pc_3 <= 2150 then
                      if _pc_3 <= 2149 then
                        if _pc_3 <= 2148 then
                          if v2 then
                            _pc_3 = 760
                          else
                            _pc_3 = 280
                          end
                        else
                          if v2 then
                            _pc_3 = 879
                          else
                            _pc_3 = 895
                          end
                        end
                      else
                        if v2 then
                          _pc_3 = 281
                        else
                          _pc_3 = 895
                        end
                      end
                    else
                      if _pc_3 <= 2152 then
                        if _pc_3 <= 2151 then
                          if v2 then
                            _pc_3 = 844
                          else
                            _pc_3 = 876
                          end
                        else
                          if v2 then
                            _pc_3 = 696
                          else
                            _pc_3 = 660
                          end
                        end
                      else
                        if v then
                          _pc_3 = 305
                        else
                          _pc_3 = 579
                        end
                      end
                    end
                  else
                    if _pc_3 <= 2156 then
                      if _pc_3 <= 2155 then
                        if _pc_3 <= 2154 then
                          if v2 then
                            _pc_3 = 1459
                          else
                            _pc_3 = 1439
                          end
                        else
                          if v then
                            _pc_3 = 1582
                          else
                            _pc_3 = 1653
                          end
                        end
                      else
                        if v2 then
                          _pc_3 = 2072
                        else
                          _pc_3 = 2133
                        end
                      end
                    else
                      if _pc_3 <= 2157 then
                        if v2 then
                          _pc_3 = 113
                        else
                          _pc_3 = 190
                        end
                      else
                        if v2 then
                          _pc_3 = 1482
                        else
                          _pc_3 = 1439
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(v8, v10, v13, v9, v11, v12, _openUpv(_uv, _R, 6), _openUpv(_uv, _R, 14))
  Atlas.State.Timers.planters = (function(_u1_1)
    return function()
      local v6, v7, v9, v10
      _u1_1[1][_u1_1[2]] = v10
      v9 = Atlas.TaskManager
      v7 = v9
      v6 = v9.Cancel
      v9 = Atlas.Config.planters.enabled
      if not v9 then
        v9 = Atlas.Config.autoquest.planters
      end
      v6(v7, "planters", v9, Atlas.TaskManager.task1, "cancelled", true)
      v9 = Atlas.TaskManager
      v7 = v9
      v6 = v9.Cancel
      v9 = Atlas.Config.planters.enabled
      if v9 then
        if Atlas.Config.planters.method ~= "Nectar" then
          v9 = Atlas.Config.planters.method == "Manual"
          if v9 then
            v9 = Atlas.Config.planters.manual.farmfield
          end
        else
          v9 = Atlas.Config.planters.nectar.farmfield
          if not v9 then
            v9 = Atlas.Config.planters.method == "Manual"
            if v9 then
              v9 = Atlas.Config.planters.manual.farmfield
            end
          end
        end
      end
      v6(v7, "planterfield", v9, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))
  _R[14] = bit32.bxor(_R[14], _toU32(0 --[[vm_key_m]] - 3778036345))

  -- === Task: planters ===
  task_Planters = (function(_u1_1, _c1_2)
    return function(p1)
      local curPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
      local curF = curPos and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(curPos)
      if NON_PLANTABLE_FIELDS[curF] or (Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "antchallenge") then
        return
      end
      if p1.nointerrupt then
        if Atlas.Config.toys.intwhitelist then
          if not Atlas.Config.toys.intwhitelist.Planters then
            return
          end
        else
          return
        end
      end
      if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
        return
      elseif Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25) then
        return
      else
        _u1_1[1][_u1_1[2]] = nil
        local _activePlanters = Atlas.Features.GetActivePlanters()
        if type(_activePlanters) ~= "table" then
          return
        end
        if _c1_2(p1, _activePlanters) then
          return true
        else
          return
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), v15)
  Atlas.TaskManager:Add("planters", task_Planters, nil, "planters", { "passive" })
  _closeUpv(_uv, _R, 6)
  _closeUpv(_uv, _R, 14)
  return
end

return M
