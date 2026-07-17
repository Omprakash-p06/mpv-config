local mp = require 'mp'

local function apply_profile(profile_name)
    -- Expose the active profile name to user-data for uosc menu integration natively
    mp.set_property_native("user-data/quality-profile", profile_name)

    -- Apply the core quality profile from profiles.conf
    mp.command("apply-profile " .. profile_name)
    
    -- Check 4k status
    local height = mp.get_property_number("height") or 0
    local width = mp.get_property_number("width") or 0
    local is_4k = (height >= 2160 or width >= 3840)

    -- Dynamically apply 4K downscaler ONLY if content is 4K and profile is NOT Fast
    if is_4k and profile_name ~= "Fast" then
        mp.command("apply-profile 4k-Downscaling")
    end
end

-- Save active profile state (defaults to Balanced)
local current_profile = "Balanced"

mp.register_script_message("set-quality-profile", function(name)
    current_profile = name
    apply_profile(name)
end)

-- Re-apply on file-loaded (in case resolution changes or new file starts)
mp.register_event("file-loaded", function()
    apply_profile(current_profile)
end)
