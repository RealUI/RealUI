local _, private = ...

--[[ The text work: finds web addresses in a finished chat line and shortens the
     channel name in front of it. Plain string functions, no game calls, so it can
     be run outside the game. Callers check for secret text first. ]]

local find, match, sub = string.find, string.match, string.sub
local concat = table.concat

local Text = {}
private.Text = Text

-- What an address may hold. No "|", space or control character, so an address can
-- neither end its own link nor start another one. The bytes 128-211 let through
-- accented, Greek and Cyrillic letters, but not Chinese or Korean ones, which
-- follow an address without a space.
local ADDRESS_CHARS = "[%w%-%._~:/%?#%[%]@!%$&'%(%)%*%+,;=%%\128-\211]"
local MAX_LENGTH = 255

local LINK_PREFIX = "addon:RealUI_Chat:url:"
local LINK_FORMAT = "|cff71d5ff|H" .. LINK_PREFIX .. "%s|h%s|h|r"

-- Punctuation at the end belongs to the sentence, and so does a closing bracket
-- that was not opened inside the address.
local function TrimEnd(text)
    while true do
        local last = sub(text, -1)
        if last == "" then return text end
        if find(last, "[%.,;:!%?'%*]") then
            text = sub(text, 1, -2)
        elseif last == ")" or last == "]" then
            local open = last == ")" and "%(" or "%["
            local _, opened = text:gsub(open, "")
            local _, closed = text:gsub("%" .. last, "")
            if closed <= opened then return text end
            text = sub(text, 1, -2)
        else
            return text
        end
    end
end

-- The last position of the address whose host starts at `hostStart`, or nil.
local function FindEnd(text, hostStart, needsEnding)
    local host = match(text, "^%w[%w%-%.]*", hostStart)
    if not host then return end
    host = match(host, "^(.-)[%.%-]*$")
    if find(host, "..", 1, true) or not find(host, "%.%w+$") then return end
    if needsEnding and not find(host, "%.%a%a+$") then return end

    local stop = hostStart + #host - 1
    local port = match(text, "^:%d+", stop + 1)
    if port then stop = stop + #port end

    if find(text, "^[/%?#]", stop + 1) then
        local rest = match(text, "^" .. ADDRESS_CHARS .. "+", stop + 1)
        -- "https://a.com/x,https://b.com": the second address is its own
        local nextOne = find(rest, "[,;%)][Hh][Tt][Tt][Pp][Ss]?://")
        if nextOne then rest = sub(rest, 1, nextOne - 1) end
        stop = stop + #TrimEnd(rest)
    end
    return stop
end

-- "https://", "www.", or a name with a "/" behind it ("discord.gg/abc").
local STARTS = {
    { pattern = "[Hh][Tt][Tt][Pp][Ss]?://" },
    { pattern = "[Ww][Ww][Ww]%.%w", bare = true },
    { pattern = "%w[%w%-%.]*%.%a%a+/", bare = true },
}

-- The first address at or after `init`: where it starts and ends, or nil.
local function FindAddress(text, init)
    local first, last
    for i = 1, #STARTS do
        local start = STARTS[i]
        local from = init
        while true do
            local s, e = find(text, start.pattern, from)
            if not s or (first and s >= first) then break end
            local stop
            if not start.bare then
                stop = FindEnd(text, e + 1)
            elseif s == 1 or not find(sub(text, s - 1, s - 1), "[%w@/%.%-_\128-\255]") then
                stop = FindEnd(text, s, true)
            end
            if stop and stop - s < MAX_LENGTH then
                first, last = s, stop
                break
            end
            from = start.bare and s + 1 or e + 1
        end
    end
    return first, last
end

-- Adds a stretch without any escape code to `out`; true if an address was in it.
local function LinkPlain(text, out)
    local init, found = 1, false
    while true do
        local s, e = FindAddress(text, init)
        if not s then break end
        local address = sub(text, s, e)
        out[#out + 1] = sub(text, init, s - 1)
        out[#out + 1] = LINK_FORMAT:gsub("%%s", function() return address end)
        init, found = e + 1, true
    end
    out[#out + 1] = sub(text, init)
    return found
end

-- The last position of the next |h, or nil. "||" is a written bar, no code.
local function FindLinkMark(text, pos)
    while true do
        pos = find(text, "|", pos, true)
        if not pos then return end
        if sub(text, pos + 1, pos + 1) == "h" then return pos + 1 end
        pos = pos + 2
    end
end

-- The last position of the escape code at `pos`, or nil if it is not closed.
local function FindEscapeEnd(text, pos)
    local kind = sub(text, pos + 1, pos + 1)
    local _, stop
    if kind == "H" then -- a link: |Hdata|htext|h
        stop = FindLinkMark(text, pos + 2)
        stop = stop and FindLinkMark(text, stop + 1)
    elseif kind == "T" then
        _, stop = find(text, "|t", pos + 2, true)
    elseif kind == "A" then
        _, stop = find(text, "|a", pos + 2, true)
    elseif kind == "K" then
        _, stop = find(text, "|k", pos + 2, true)
    elseif kind == "c" then
        _, stop = find(text, "^%x%x%x%x%x%x%x%x", pos + 2)
        if not stop then _, stop = find(text, "^n[^:|]*:", pos + 2) end
    else
        stop = pos + 1
    end
    return stop
end

-- The line with its web addresses made into links, or nil if it has none. Links,
-- icons, colors and protected names already in it are copied as they are.
function Text.LinkAddresses(line)
    local out, pos, found = {}, 1, false
    while true do
        local bar = find(line, "|", pos, true)
        local stop = bar and FindEscapeEnd(line, bar)
        if LinkPlain(sub(line, pos, bar and bar - 1), out) then found = true end
        if not bar then break end
        if not stop then
            out[#out + 1] = sub(line, bar)
            break
        end
        out[#out + 1] = sub(line, bar, stop)
        pos = stop + 1
    end
    return found and concat(out) or nil
end

-- The address in a clicked link, or nil if the link is not ours. The link comes
-- from a chat line, so it is checked again.
function Text.GetAddress(link)
    if sub(link, 1, #LINK_PREFIX) ~= LINK_PREFIX then return end
    local address = sub(link, #LINK_PREFIX + 1)
    if #address <= MAX_LENGTH and find(address, "^" .. ADDRESS_CHARS .. "+$") then
        return address
    end
end

-- "[2. Trade - City]" as "[2. Trade]" (mode "short") or "[2]" (mode "number"), or
-- nil if nothing changes. Only the text shown changes, not the link behind it.
function Text.ShortenChannel(line, mode)
    local s, e, front, number, name = find(line, "(|Hchannel:channel:%d+|h%[)(%d+)%. ([^|]-)%]|h")
    if not s then return end
    local short
    if mode == "number" then
        short = number
    elseif mode == "short" then
        -- Blizzard's own rule for the name without the zone (GetColoredChatName)
        local base = match(name, "^(.-)%s%-%s")
        short = base and base ~= "" and number .. ". " .. base
    end
    if not short then return end
    return sub(line, 1, s - 1) .. front .. short .. "]|h" .. sub(line, e + 1)
end
