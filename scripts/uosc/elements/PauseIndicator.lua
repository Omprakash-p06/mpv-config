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
	self.base_icon_opacity = options.pause_indicator == 'flash' and 1 or 0.8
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

	-- Subtle dark scrim when paused (static only)
	if self.fadeout then
		ass:rect(0, 0, display.width, display.height, {color = bg, opacity = self.opacity * 0.25})
	end

	-- Cinematic Glass center controls: [prev] [●play] [next]
	local cx, cy = display.width / 2, display.height / 2

	-- Sizes from spec: play circle 70px diameter, prev/next 34px, spacing 34px
	-- Scale relative to display height so it stays proportional
	local scale = math.min(display.width, display.height) / 600
	local play_circle_r = math.max(35, math.floor(35 * scale))  -- radius = 35px (diameter 70px)
	local arrow_size = math.max(22, math.floor(22 * scale))      -- prev/next icon size
	local spacing = play_circle_r + math.max(34, math.floor(34 * scale))  -- center-to-center distance

	local icon_opacity = self.base_icon_opacity * self.opacity

	-- Prev button (skip_previous icon)
	ass:icon(cx - spacing, cy, arrow_size, 'skip_previous',
		{border = options.text_border * state.scale, opacity = icon_opacity}
	)

	-- Center play circle — solid white circle with dark play triangle inside
	-- Draw white filled circle as background
	local pr = play_circle_r
	ass:rect(cx - pr, cy - pr, cx + pr, cy + pr, {
		color = 'ffffff', opacity = icon_opacity, radius = pr
	})
	-- Play arrow icon in dark color centered inside the circle
	ass:icon(cx, cy, pr * 1.0, self.paused and 'play_arrow' or 'pause',
		{color = '0c101a', border = 0, opacity = icon_opacity}
	)

	-- Next button (skip_next icon)
	ass:icon(cx + spacing, cy, arrow_size, 'skip_next',
		{border = options.text_border * state.scale, opacity = icon_opacity}
	)

	return ass
end

return PauseIndicator
