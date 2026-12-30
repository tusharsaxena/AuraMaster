-- Not a suite: AceGUI EditBoxes that behave as the client's do, for the save box cases
-- (tests/test_save_boxes.lua). The kit's fake has no real edit frame, so on it O.SaveBox falls back to a
-- plain box with no state.
--
--   local bench = dofile("tests/save_box_bench.lua")(m)   -- m: a fresh environment's mock
--   bench.run(function() ... end)        -- widgets made inside behave; the environment is put back after
--   bench.type(widget, "text")           -- the player clicks into the box and types
--   bench.press(widget, "Enter")         -- or "Escape"
--   bench.click(widget)                  -- the Save button inside the box
--   bench.leave(widget)                  -- the keys go elsewhere
--   bench.frame()                        -- the next frames: every timer but the green seconds'
--   bench.wait()                         -- the two green seconds pass
--   bench.edge(widget)                   -- is the state edge drawn?
--
-- Modeled, because the save box leans on it: SetText fires OnTextChanged, HookScript chains, focus moves
-- only on a change, hooksecurefunc runs its hook, and a container releases its children.

-- The first version is PanelMaster's (its SB-PM-02); `frame` is this addon's, whose redraws are asked for
-- on the next frame (NS.RequestPanelRefresh).

return function(mocks)
    local B, queue = {}, {}

    local function fire(eb, name, ...)
        local script = eb.__sb.scripts[name]
        if script then script(eb, ...) end
    end

    --- The words of the Save button, which the mock's font strings do not keep.
    local function keepText(fs)
        local text
        rawset(fs, "SetText", function(_, t) text = t end)
        rawset(fs, "GetText", function() return text end)
        return fs
    end

    local function editFrame()
        local eb = mocks.CreateFrame("EditBox")
        local sb = { scripts = {}, text = "", focus = false }
        eb.__sb = sb
        rawset(eb, "SetScript", function(_, name, fn) sb.scripts[name] = fn end)
        rawset(eb, "GetScript", function(_, name) return sb.scripts[name] end)
        rawset(eb, "HookScript", function(_, name, fn)
            local had = sb.scripts[name]
            sb.scripts[name] = function(...)
                if had then had(...) end
                return fn(...)
            end
        end)
        rawset(eb, "SetText", function(self, text)
            sb.text = tostring(text)
            fire(self, "OnTextChanged", false)
        end)
        rawset(eb, "GetText", function() return sb.text end)
        rawset(eb, "SetTextInsets", function(_, ...) sb.insets = { ... } end)
        rawset(eb, "HasFocus", function() return sb.focus end)
        rawset(eb, "SetFocus", function(self)
            if sb.focus then return end
            sb.focus = true
            fire(self, "OnEditFocusGained")
        end)
        rawset(eb, "ClearFocus", function(self)
            if not sb.focus then return end
            sb.focus = false
            fire(self, "OnEditFocusLost")
        end)
        return eb
    end

    -- AceGUIWidget-EditBox.lua's own methods and scripts, the ones the save box meets.
    local function editBox(w)
        local eb, base = editFrame(), w.SetDisabled
        w.editbox = eb
        w.SetText = function(_, text) eb:SetText(text or "") end
        w.GetText = function() return eb:GetText() end
        w.SetFocus = function() eb:SetFocus() end
        w.ClearFocus = function() eb:ClearFocus() end
        w.DisableButton = function(self, off) self.disablebutton = off end
        w.SetDisabled = function(self, off)
            if base then base(self, off) end
            self.disabled = off
            if off then eb:ClearFocus() end
        end
        eb:SetScript("OnEnterPressed", function() w:__fire("OnEnterPressed", eb:GetText()) end)
        eb:SetScript("OnEscapePressed", function() eb:ClearFocus() end)
    end

    function B.run(body)
        local gui = mocks.LibStub("AceGUI-3.0", true)
        local create, hook, timer = gui.Create, mocks.hooksecurefunc, mocks.C_Timer
        local make = mocks.CreateFrame
        mocks.CreateFrame = function(ftype, name, parent, ...)
            local f = make(ftype, name, parent, ...)
            if ftype == "Button" and type(parent) == "table" and rawget(parent, "__sb") then
                local font = f.CreateFontString
                rawset(f, "CreateFontString", function(...) return keepText(font(...)) end)
            end
            return f
        end
        queue = {}
        gui.Create = function(self, wtype)
            local w = create(self, wtype)
            if wtype == "EditBox" then editBox(w) end
            w.ReleaseChildren = function(group)
                local kids = group.children or {}
                group.children = {}
                for _, kid in ipairs(kids) do gui:Release(kid) end
                return group
            end
            return w
        end
        mocks.hooksecurefunc = function(target, name, fn)
            if type(target) ~= "table" then return hook(target, name, fn) end
            local had = target[name]
            target[name] = function(...)
                local a, b, c = had(...)
                fn(...)
                return a, b, c
            end
        end
        -- Only the green seconds are held back; every other timer is the environment's own.
        mocks.C_Timer = setmetatable({ After = function(delay, run)
            if delay ~= 2 then return timer.After(delay, run) end
            queue[#queue + 1] = run
        end }, { __index = timer })
        local ok, err = pcall(body)
        gui.Create, mocks.hooksecurefunc, mocks.C_Timer = create, hook, timer
        mocks.CreateFrame = make
        if not ok then error(err, 0) end
    end

    function B.type(w, text)
        w.editbox:SetFocus()
        w.editbox.__sb.text = text
        fire(w.editbox, "OnTextChanged", true)
    end
    function B.press(w, key) fire(w.editbox, "On" .. key .. "Pressed") end
    function B.leave(w) w.editbox:ClearFocus() end
    --- Three frames of this environment: a redraw may ask for another.
    function B.frame()
        for _ = 1, 3 do mocks.__fireTimers() end
    end
    function B.wait()
        local due = queue
        queue = {}
        for _, run in ipairs(due) do run() end
    end

    local function face(w) return rawget(w.editbox, "__lkSaveBox").face end
    function B.click(w) local b = face(w).save; b:GetScript("OnClick")(b) end
    function B.edge(w) return face(w).edge:IsShown() end
    function B.word(w) return face(w).label:GetText() end   -- kept by keepText, in B.run

    return B
end
