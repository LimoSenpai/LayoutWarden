-- The release notes of LayoutWarden. LimoUINews.lua has the window, which the LimoUI
-- addons share. Nothing in it scrolls, so keep the titles to a few words.
local _, addon = ...

local CURRENT_VERSION = "v1.1.0"
local ICONS = "Interface\\Icons\\"

-- The newest version first. In each, put what matters most at the top.
--   group: "new", "improved", "fixed" or "more"
--   id:    "news.<id>" is the title and "news.<id>.text" the details, below
local RELEASES = {
    {
        version = "v1.1.0",
        { group = "new", id = "limoui", icon = ICONS .. "INV_Misc_Gear_01" },
        { group = "new", id = "broker", icon = ICONS .. "INV_Misc_Note_01" },
        { group = "more", id = "news", icon = ICONS .. "INV_Letter_15" },
        { group = "more", id = "separate", icon = ICONS .. "INV_Misc_Gear_01" },
    },
}

local TEXTS = {
    ["news.title"] = "What's new in LayoutWarden %s",
    ["news.title.all"] = "What's new",
    ["news.older"] = "Older notes",
    ["news.newer"] = "Newer notes",
    ["news.new"] = "New",
    ["news.improved"] = "Improved",
    ["news.fixed"] = "Fixed",
    ["news.more"] = "Also",
    ["news.limoui"] = "Settings in LimoUI",
    ["news.limoui.text"] = "If you have LimoUI, LayoutWarden's settings are a page in its window, and the Settings button opens it.",
    ["news.broker"] = "On your data bars",
    ["news.broker.text"] = "Add LayoutWarden to EllesmereUI DataBars or another data broker display. A click opens the panel, a right click the settings.",
    ["news.news"] = "What's new",
    ["news.news.text"] = "This window shows what changed after an update. Open it again with Release notes in the settings.",
    ["news.separate"] = "LimoUI is separate",
    ["news.separate.text"] = "LimoUI is a separate addon. It's on Wago first, and the CurseForge version will follow later when the review process is done.",
}

local function IsNewer(version, than)
    local a, b = version:gmatch("%d+"), than:gmatch("%d+")
    for _ = 1, 3 do
        local x, y = tonumber(a()) or 0, tonumber(b()) or 0
        if x ~= y then
            return x > y
        end
    end
    return false
end

local function MarkSeen()
    addon.db.seenVersion = CURRENT_VERSION
end

LimoUINews:Register({
    name = "LayoutWarden",
    version = CURRENT_VERSION,
    releases = RELEASES,
    text = function(key)
        return TEXTS[key] or key
    end,
    markSeen = MarkSeen,
    skin = function(window)
        addon.SkinNews(window)
    end,
})

-- Nothing is news to someone who is new to the addon
addon.SkipNews = MarkSeen

function addon.AnnounceNews()
    if not addon.db.seenVersion or IsNewer(RELEASES[1].version, addon.db.seenVersion) then
        LimoUINews:Announce("LayoutWarden")
    end
end

function addon.ToggleNews()
    if LimoUINews:IsShowing("LayoutWarden") then
        LimoUINews:Hide()
    else
        LimoUINews:Show("LayoutWarden")
    end
end
