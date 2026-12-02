-- tests/handle_recorder.lua — rebuilding a container's drag handle under a CreateFrame that records
-- every setter its look and placement go through, per frame, in call order. Shared by
-- tests/test_anchors.lua and tests/test_anchors_handle.lua, which it was lifted out of when the handle
-- cases were peeled into a suite of their own (AM-ATS-02).
--
-- Not a suite (tests/run.lua does not list it) and not part of the vendored kit.
--
--     local HR = dofile("tests/handle_recorder.lua")
--     local h = HR.recordedHandle(mocks, NS, inst)
--     local point = HR.last(h, "SetPoint")

local M = {}

-- Every setter the handle's look and placement go through, recorded in call order per frame.
local RECORDED = {
    "SetPoint", "SetAllPoints", "ClearAllPoints", "SetWidth", "SetHeight", "SetSize",
    "SetBackdrop", "SetBackdropColor", "SetBackdropBorderColor", "SetTextColor", "SetTexture",
    "RegisterForDrag",
}

local BS = dofile("tests/border_strips.lua")

--- Rebuild container `inst`'s handle under a CreateFrame that records every frame it makes.
--- Font strings come back as their frame from the kit stub, so a label's setters land on the frame
--- that made it. The strip's own textures (its fill and its edge strips) are region recorders
--- (BS.recorderTextures), so each is read apart; the help mark's icon lands on the help frame.
function M.recordedHandle(mocks, NS, inst)
    local real = mocks.CreateFrame
    mocks.CreateFrame = function(...)
        local f = real(...)
        if select(3, ...) == inst.anchor then BS.recorderTextures(f) end
        f.__rec = {}
        for _, m in ipairs(RECORDED) do
            rawset(f, m, function(self, ...)
                local log = self.__rec[m] or {}
                self.__rec[m] = log
                log[#log + 1] = { ... }
                return self
            end)
        end
        return f
    end
    local handle = NS.Anchors.BuildHandle(inst)
    mocks.CreateFrame = real
    inst.handle = handle
    return handle
end

--- Since PS-AM the library places the strip on its container's strip extent (modules/Anchors.lua,
--- placeExtent), so where a strip sits is two points: the strip's on the extent ("BOTTOM" on "TOP",
--- or "TOP" on "BOTTOM", GAP out, centered) and the extent's on the anchor (the block's corner, out
--- past a shown label). One UpdateHandle with both recorded, on a container whose handle is not a
--- recorded one; answers the last point of each.
function M.placement(NS, inst)
    if not inst.stripExtent then NS.Anchors.UpdateHandle(inst, true) end
    local strip, ext = {}, {}
    rawset(inst.handle, "SetPoint", function(_, ...) strip[#strip + 1] = { ... } end)
    rawset(inst.stripExtent, "SetPoint", function(_, ...) ext[#ext + 1] = { ... } end)
    NS.Anchors.UpdateHandle(inst, true)
    rawset(inst.handle, "SetPoint", nil)
    rawset(inst.stripExtent, "SetPoint", nil)
    return strip[#strip], ext[#ext]
end

--- Arm container `inst`'s strip extent so it answers the size it is given, as the client's GetWidth
--- does: the kit's frames answer 0 until a test arms them (mock_base.lua, `__setGeom`), and the
--- library sizes the strip to max(the extent's width, Measure()). Made by one unlocked placement
--- where it does not exist yet.
function M.armExtent(NS, inst)
    if not inst.stripExtent then NS.Anchors.UpdateHandle(inst, true) end
    local ext = inst.stripExtent
    rawset(ext, "SetSize", function(self, w, h) return self:__setGeom(w, h) end)
    rawset(ext, "SetWidth", function(self, w) return self:__setGeom(w, self.__geomH or 0) end)
    rawset(ext, "SetHeight", function(self, h) return self:__setGeom(self.__geomW or 0, h) end)
    return ext
end

--- Count the label measures a pass makes for its cached label (modules/Anchors.lua, stripLabel),
--- leaving out the one the library's own fit makes on every placement (handle:ApplyWidth inside
--- handle:Place, PS-AM). Answers a table whose `calls` counts from here on.
function M.countMeasures(mocks, inst)
    local lib = mocks.LibStub("LibKa0s-Widgets-1.0")
    local measurer = lib.__DragHandleMeasurer
    local n, fitting = { calls = 0 }, false
    lib.__DragHandleMeasurer = function(...)
        if not fitting then n.calls = n.calls + 1 end
        return measurer(...)
    end
    local apply = inst.handle.ApplyWidth
    rawset(inst.handle, "ApplyWidth", function(self, ...)
        fitting = true
        local w = apply(self, ...)
        fitting = false
        return w
    end)
    return n
end

--- The last call recorded for `method` on frame `f`, and how many calls it had.
function M.last(f, method)
    local log = f.__rec[method] or {}
    return log[#log], #log
end

return M
