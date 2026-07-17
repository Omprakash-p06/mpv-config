-- quality-profiles.lua
-- Manages quality profiles and provides a dynamic profiles menu with active indicator

local mp = require 'mp'
local utils = require 'mp.utils'

-- Profile definitions
local profiles = {
    {name = 'HighQuality', title = 'High Quality', hint = 'Best visuals'},
    {name = 'Balanced',    title = 'Balanced',     hint = 'Recommended'},
    {name = 'Fast',        title = 'Fast',          hint = 'Performance'},
}

-- Current active profile (defaults to Balanced)
local current_profile = 'Balanced'

-- Apply a named quality profile
local function apply_profile(profile_name)
    -- Store active profile in user-data so other scripts can read it
    mp.set_property_native('user-data/quality-profile', profile_name)

    -- Apply the base quality profile from profiles.conf
    mp.command('apply-profile ' .. profile_name)

    -- 4K downscaling: only apply when content is 4K and profile isn't Fast
    local height = mp.get_property_number('height') or 0
    local width  = mp.get_property_number('width')  or 0
    if (height >= 2160 or width >= 3840) and profile_name ~= 'Fast' then
        mp.command('apply-profile 4k-Downscaling')
    end
end

-- Build and open the profiles menu via uosc open-menu message
local function show_profiles_menu()
    local items = {}
    for _, p in ipairs(profiles) do
        local is_active = (p.name == current_profile)
        items[#items + 1] = {
            title  = p.title,
            hint   = p.hint,
            value  = 'script-message set-quality-profile ' .. p.name,
            active = is_active,
            icon   = is_active and 'check' or nil,
        }
    end

    local menu = {
        type  = 'profiles',
        title = 'Quality Profiles',
        items = items,
        keep_open = false,
    }

    mp.commandv('script-message-to', 'uosc', 'open-menu', utils.format_json(menu))
end

-- Handle profile selection via script-message
mp.register_script_message('set-quality-profile', function(name)
    current_profile = name
    apply_profile(name)
    mp.osd_message('Profile: ' .. name, 2)
end)

-- Handle the profiles menu open request
mp.register_script_message('show-profiles-menu', show_profiles_menu)

-- Re-apply on file load (handles resolution-dependent 4K downscaling)
mp.register_event('file-loaded', function()
    apply_profile(current_profile)
end)
