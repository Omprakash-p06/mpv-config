local Element = require('elements/Element')

---@class PauseIndicator : Element
local PauseIndicator = class(Element)

function PauseIndicator:new() return Class.new(self) --[[@as PauseIndicator]] end
function PauseIndicator:init()
	Element.init(self, 'pause_indicator', {render_order = 3})
	self.ignores_curtain = true
	self.paused = state.pause
	self.opacity = 0
	self.fadeout = false
	self:init_options()
end

function PauseIndicator:init_options()
	self.base_icon_opacity = options.pause_indicator == 'flash' and 1 or 0.85
	self.type = options.pause_indicator
	self:on_prop_pause()
end

function PauseIndicator:flash()
	-- Can't wait for pause property event listener to set this, because when this is used inside a binding like:
	-- cycle pause; script-binding uosc/flash-pause-indicator
	-- The pause event is not fired fast enough, and indicator starts rendering with old icon.
	self.paused = mp.get_property_native('pause')
	self.fadeout, self.opacity = false, 1
	self:tween_property('opacity', 1, 0, 300)
end

-- Decides whether static indicator should be visible or not.
function PauseIndicator:decide()
	self.paused = mp.get_property_native('pause') -- see flash() for why this line is necessary
	self.fadeout, self.opacity = self.paused, self.paused and 1 or 0
	request_render()

	-- Workaround for an mpv race condition bug during pause on windows builds, which causes osd updates to be ignored.
	-- .03 was still loosing renders, .04 was fine, but to be safe I added 10ms more
	mp.add_timeout(.05, function() osd:update() end)
end

function PauseIndicator:on_prop_pause()
	if Elements:v('timeline', 'pressed') then return end
	if options.pause_indicator == 'flash' then
		if self.paused ~= state.pause then self:flash() end
	elseif options.pause_indicator == 'static' then
		self:decide()
	end
end

function PauseIndicator:on_options()
	self:init_options()
	if self.type == 'flash' then self.opacity = 0 end
end

function PauseIndicator:render()
	if self.opacity == 0 then return end

	local ass = assdraw.ass_new()

	-- Subtle dark vignette-style scrim when paused (static mode only)
	if self.fadeout then
		ass:rect(0, 0, display.width, display.height, {color = bg, opacity = self.opacity * 0.22})
	end

	local cx, cy = display.width / 2, display.height / 2

	-- Scale proportionally to display size — targeting ~70px circle diameter at 1080p
	local base_scale = math.min(display.width, display.height) / 1080
	local play_r = math.max(28, math.floor(35 * base_scale))   -- play circle radius
	local skip_size = math.max(18, math.floor(22 * base_scale)) -- skip icon size
	-- Center-to-center spacing: circle radius + gap
	local skip_cx = play_r + math.max(30, math.floor(38 * base_scale))

	local io = self.base_icon_opacity * self.opacity

	if self.paused then
		-- === PAUSED: show [ |◀◀ ] [ ●▶ ] [ ▶▶| ] ===

		-- Left: skip_previous
		ass:icon(cx - skip_cx, cy, skip_size, 'skip_previous',
			{color = 'ffffff', border = 1.5, border_color = '000000', opacity = io * 0.9}
		)

		-- Center: white filled circle with dark play triangle
		ass:rect(cx - play_r, cy - play_r, cx + play_r, cy + play_r, {
			color = 'ffffff', opacity = io, radius = play_r
		})
		-- Play icon slightly right of center (optical compensation for triangle)
		ass:icon(cx, cy, play_r * 1.05, 'play_arrow',
			{color = '0c101a', border = 0, opacity = io}
		)

		-- Right: skip_next
		ass:icon(cx + skip_cx, cy, skip_size, 'skip_next',
			{color = 'ffffff', border = 1.5, border_color = '000000', opacity = io * 0.9}
		)

	else
		-- === PLAYING: brief flash of play_arrow on resume ===
		local size = math.max(40, math.floor(50 * base_scale))
		size = size + size * (1 - self.opacity)
		ass:icon(cx, cy, size, 'play_arrow',
			{color = 'ffffff', border = 1.5, border_color = '000000', opacity = io}
		)
	end

	return ass
end

return PauseIndicator
