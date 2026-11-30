local _dir = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])") or "./"
local function lrequire(name)
    local key = _dir .. name
    if not package.loaded[key] then
        package.loaded[key] = assert(loadfile(_dir .. name .. ".lua"))()
    end
    return package.loaded[key]
end
local function lrequire_common(name)
    local key = _dir .. "common/" .. name
    if not package.loaded[key] then
        package.loaded[key] = assert(loadfile(_dir .. "common/" .. name .. ".lua"))()
    end
    return package.loaded[key]
end

local Device      = require("device")
local Menu        = require("ui/widget/menu")
local UIManager   = require("ui/uimanager")
local _           = require("i18n")
local T           = require("ffi/util").template

local board_module      = lrequire("board")
local SudokuBoardWidget = lrequire("board_widget")

local common          = lrequire_common("base_screen")
local BaseScreen      = common.BaseScreen
local DIFFICULTY_ORDER  = common.DIFFICULTY_ORDER
local DIFFICULTY_LABELS = common.DIFFICULTY_LABELS
local generateWithProgress = common.generateWithProgress

local DeviceScreen = Device.screen

-- ---------------------------------------------------------------------------
-- SudokuScreen
-- ---------------------------------------------------------------------------

local GAME_RULES_EN = _([[
Sudoku — Rules

Fill the 9×9 grid with the digits 1–9.

Each row, each column, and each of the nine 3×3 boxes must contain every digit from 1 to 9 exactly once.

Given digits are fixed and cannot be changed.

Other grid sizes follow the same rules with their own boxes: 4×4, 6×6, 12×12 and 16×16. Beyond 9, the letters A to G stand for 10 to 16.

Extra rules on 9×9 (menu: Rule):
• Anti-knight: two cells a knight's move apart (two steps one way, one step across) never hold the same digit;
• Anti-king: two cells touching diagonally never hold the same digit.

Tip: use Note mode to pencil in candidate digits before committing.]])

local GAME_RULES_FR = [[
Sudoku — Règles

Remplissez la grille 9×9 avec les chiffres de 1 à 9.

Chaque ligne, chaque colonne et chacun des neuf carrés 3×3 doit contenir tous les chiffres de 1 à 9 exactement une fois.

Les chiffres donnés sont fixes et ne peuvent pas être modifiés.

Les autres tailles de grille (4×4, 6×6, 12×12 et 16×16) suivent les mêmes règles avec leurs propres carrés. Au-delà de 9, les lettres A à G valent 10 à 16.

Règles en plus sur 9×9 (menu : Règle) :
• Anti-cavalier : deux cases séparées par un saut de cavalier (deux pas dans un sens, un de côté) ne portent jamais le même chiffre ;
• Anti-roi : deux cases qui se touchent en diagonale ne portent jamais le même chiffre.

Conseil : utilisez le mode Note pour inscrire en petit les chiffres candidats avant de vous décider.
]]

local RULE_LABELS = {
    classic    = _("Classic sudoku"),
    antiknight = _("Anti-knight"),
    antiking   = _("Anti-king"),
}

local SudokuScreen = BaseScreen:extend{}

function SudokuScreen:buildLayout()
    local title_bar = self:buildTitleBar(_("Sudoku"), function()
        local items = {
            { text = _("New game"),                    callback = function() self:onNewGame() end },
            { text = self:getGridButtonText(),         callback = function() self:openGridMenu() end },
            { text = self:getDifficultyButtonText(),   callback = function() self:openDifficultyMenu() end },
            { text = self.board:isShowingSolution() and _("Hide solution") or _("Show solution"),
              callback = function() self:toggleSolution() end },
            { text = self.plugin:isDailyCompletedToday() and _("Daily Challenge ✓") or _("Daily Challenge"),
              callback = function()
                  self:closeScreen()
                  self.plugin:showDailyChallenge()
              end },
            self:makeRulesButtonConfig(GAME_RULES_EN, GAME_RULES_FR),
        }
        -- The Rule entry: on 9x9 outside the Daily Challenge only.
        if self:canChooseRule() then
            table.insert(items, 4, { text = T(_("Rule: %1"), RULE_LABELS[self.board.rule or "classic"]),
                                     callback = function() self:openRuleMenu() end })
        end
        return items
    end)
    local controls = self:buildKeypadControls()
    self.board_widget = SudokuBoardWidget:new{
        board              = self.board,
        max_size           = self:getBoardMaxSize(title_bar, controls),
        onSelectionChanged = function() self:updateStatus() end,
    }
    self:placeBoard(title_bar, self.board_widget, controls)
    self:ensureShowButtonState()
    self:updateNoteButton()
    self:updateUndoButton()
    self:updateDigitButtons()
    self:updateDifficultyButton()
    self:updateGridButton()
    self:updateStatus()
end

-- ---------------------------------------------------------------------------
-- Sudoku-specific button helpers
-- ---------------------------------------------------------------------------

function SudokuScreen:getDifficultyButtonText()
    local label = DIFFICULTY_LABELS[self.board.difficulty] or self.board.difficulty
    return T(_("Difficulty: %1"), label)
end

-- The extra rules: 9x9 only, and not in the Daily Challenge (one classic
-- puzzle for everyone).
function SudokuScreen:canChooseRule()
    return self.board.grid_id == board_module.RULE_GRID and self.plugin.active_mode ~= "daily"
end

function SudokuScreen:getStatusExtra()
    local rule = self.board.rule or "classic"
    if rule == "classic" then return nil end
    return RULE_LABELS[rule]
end

-- The solver's pair step, named for the rule in hints.
function SudokuScreen:techniqueLabel(technique)
    if technique == "kropki" then
        if self.board.rule == "antiknight" then return _("the anti-knight rule") end
        if self.board.rule == "antiking" then return _("the anti-king rule") end
    end
    return BaseScreen.techniqueLabel(self, technique)
end

function SudokuScreen:openRuleMenu()
    if not self:canChooseRule() then return end
    local menu
    local items = {}
    for _, rule in ipairs(board_module.RULES) do
        items[#items + 1] = {
            text     = RULE_LABELS[rule],
            checked  = (rule == (self.board.rule or "classic")),
            callback = function()
                if menu then UIManager:close(menu) end
                if rule ~= self.board.rule then
                    self.board.rule = rule
                    common.BaseScreen.onNewGame(self)
                end
                return true
            end,
        }
    end
    menu = Menu:new{
        title      = _("Rule"),
        item_table = items,
        width      = math.floor(DeviceScreen:getWidth() * 0.7),
        height     = math.floor(DeviceScreen:getHeight() * 0.9),
        disable_footer_padding = true,
        show_parent = self,
    }
    UIManager:show(menu)
end

function SudokuScreen:getGridButtonText()
    return T(_("Size: %1"), self.board.n .. "×" .. self.board.n)
end

function SudokuScreen:updateGridButton()
    if not self.grid_button then return end
    self.grid_button:setText(self:getGridButtonText(), self.grid_button.width)
end

-- ---------------------------------------------------------------------------
-- Sudoku-specific menus
-- ---------------------------------------------------------------------------

function SudokuScreen:openDifficultyMenu()
    local menu
    local function selectDifficulty(level)
        if level ~= self.board.difficulty then
            generateWithProgress(self.board, level)
            self.plugin:saveState()
            self.board_widget:refresh()
            self:ensureShowButtonState()
            self:updateDigitButtons()
            self:updateStatus(T(_("Started a %1 game."), DIFFICULTY_LABELS[level] or level))
        else
            self:updateStatus()
        end
        self:updateDifficultyButton()
        if menu then UIManager:close(menu) end
        return true
    end
    local items = {}
    for _, level in ipairs(DIFFICULTY_ORDER) do
        items[#items + 1] = {
            text    = DIFFICULTY_LABELS[level] or level,
            checked = (level == self.board.difficulty),
            callback = function() return selectDifficulty(level) end,
        }
    end
    menu = Menu:new{
        title    = _("Select difficulty"),
        item_table = items,
        width    = math.floor(DeviceScreen:getWidth() * 0.7),
        height   = math.floor(DeviceScreen:getHeight() * 0.9),
        disable_footer_padding = true,
        show_parent = self,
    }
    UIManager:show(menu)
end

function SudokuScreen:openGridMenu()
    local menu
    local function selectGrid(cfg)
        if cfg.id ~= self.board.grid_id then
            UIManager:close(menu)
            self:onGridChange(cfg.id)
        else
            if menu then UIManager:close(menu) end
        end
        return true
    end
    local items = {}
    for _, cfg in ipairs(board_module.GRID_CONFIGS) do
        items[#items + 1] = {
            text    = cfg.label,
            checked = (cfg.id == self.board.grid_id),
            callback = function() return selectGrid(cfg) end,
        }
    end
    menu = Menu:new{
        title    = _("Select size"),
        item_table = items,
        width    = math.floor(DeviceScreen:getWidth() * 0.7),
        height   = math.floor(DeviceScreen:getHeight() * 0.9),
        disable_footer_padding = true,
        show_parent = self,
    }
    UIManager:show(menu)
end

-- The Daily Challenge is one fixed puzzle a day: "New game" there leaves it
-- for the regular game instead of overwriting today's puzzle with a random
-- one (which the menu entry used to do).
function SudokuScreen:onNewGame()
    if self.plugin.active_mode == "daily" then
        self:closeScreen()
        self.plugin:showGame()
        return
    end
    common.BaseScreen.onNewGame(self)
end

function SudokuScreen:onGridChange(grid_id)
    local prev_difficulty = self.board.difficulty
    local cfg  = board_module.getGridConfig(grid_id)
    local prev_rule = self.board.rule
    self.board = board_module.SudokuBoard:new(cfg)
    -- The rule carries over to a new 9x9 grid; generate() drops it on other sizes.
    self.board.rule = prev_rule
    generateWithProgress(self.board, prev_difficulty)
    self.plugin.board = self.board
    self.plugin:saveState()
    self:buildLayout()
    UIManager:setDirty(self, function() return "ui", self.dimen end)
end

return SudokuScreen
