local _, NS = ...

-- settings/Schema_Bulk.lua — the bulk bracket's host arm and stored-value equality (debug-logging-§10).
-- Peeled out of settings/Schema.lua (AMS-14, AM-42), which loads next, binds NS.SchemaBulk at file load
-- and publishes the bracket in use as NS.Bulk: the library's with LibKa0s present, this one without.
--
-- A bulk copy or reset through the seam (a page's Defaults, Reset all, ContainerManager.CopyFrom,
-- ContainerManager.ResetPositions) is ONE `[Set] <act> <scope>: N rows` line, never a [Set] per
-- row. Validation, each row's onChange and CONFIG_CHANGED still run per write: only the log
-- collapses.
--
-- While a bracket is open, the seam's two log sites (settings/Schema.lua's announceWrite and
-- logSection) are muted, and each write tallies the rows it CHANGED at the moment it stores them. N is
-- the rows the act actually wrote, so a row already at its default is not counted, which is why N comes from here
-- and not from the library's bulkEnd `count` (that counts every applyDefault that returned).
-- Tallying at the store, before any onChange runs, keeps N equal to what was stored even when an
-- onChange raises. The mute is a depth counter: a bracket inside a bracket, such as a host act
-- wrapping a library reset, sums into the outer one, and the act logs once, when the depth returns
-- to 0. An act an error stopped still logs its one line, ending " (stopped by an error)". If any
-- level reports `info.profileReset`, AceDB replaced the profile whole and NS.OnProfileReset
-- (core/AuraMaster.lua) logs it, so the bracket logs nothing.
--
-- With LibKa0s, NS.Bulk is the Schema instance's own BulkBegin / BulkEnd / BulkRun, the tally is its
-- BulkAdd and the mute test its InBulk: the same contract, one copy of it in the collection. The host
-- bracket below is the library-absent arm, and it keeps the library's shape exactly, `info` included:
-- a Run act that reset the profile sets `info.profileReset = true`.
local bulk = { depth = 0, rows = 0, profileReset = false, failed = false }

local Bulk = {}

--- Open a bracket. The Options and Slash descriptors' `bulkBegin`.
function Bulk.Begin()
    if bulk.depth == 0 then bulk.rows, bulk.profileReset, bulk.failed = 0, false, false end
    bulk.depth = bulk.depth + 1
end

--- Close a bracket and, at depth 0, log the act's one line. The descriptors' `bulkEnd`. Its `count`
--- is ignored (see above). A non-nil `err` marks the line; re-raising it is the caller's job.
function Bulk.End(act, scope, _, err, info)
    if bulk.depth == 0 then return end
    bulk.depth = bulk.depth - 1
    if type(info) == "table" and info.profileReset then bulk.profileReset = true end
    if err ~= nil then bulk.failed = true end
    if bulk.depth > 0 or bulk.profileReset then return end
    if NS.Debug then
        NS.Debug("Set", "%s %s: %s rows%s", act, scope, bulk.rows, bulk.failed and " (stopped by an error)" or "")
    end
end

--- Run `fn(info)` as one bulk act under the bracket (CopyFrom, ResetPositions, the degraded Reset
--- all). A begun bracket always closes, so the mute cannot stick: `fn` runs under pcall, End runs
--- once, then an error is re-raised unchanged. `fn` sets `info.profileReset = true` when it reset
--- the profile (the library's BulkRun contract); what it returns is ignored.
function Bulk.Run(act, scope, fn)
    local info = { profileReset = false }
    Bulk.Begin()
    local ok, err = pcall(fn, info)
    local mark = nil
    if not ok then mark = err == nil and true or err end
    Bulk.End(act, scope, nil, mark, info)
    if not ok then error(err, 0) end
end

--- Whether a bracket is open: the seam's mute test and its cue to tally.
local function inBulk() return bulk.depth > 0 end

--- Inside a bracket, add `n` changed rows to the tally. Called where a write stores, so the tally
--- is what was stored. Outside a bracket it does nothing.
local function tally(n)
    if bulk.depth > 0 then bulk.rows = bulk.rows + n end
end

-- Stored-value equality: `==` first, so -0 over 0 is no change, then tables by content, both
-- directions, recursively. With LibKa0s it is the library's SameValue; the host port below is the
-- library-absent arm and the same algorithm, so the two builds count the same N on the same act
-- (#21). The spell-id sets compare correctly by content because normalizeIdSet has integer-keyed
-- them before any write compares them.
local function sameValue(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do
        if not sameValue(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

NS.SchemaBulk = { Bracket = Bulk, InBulk = inBulk, Tally = tally, SameValue = sameValue }
