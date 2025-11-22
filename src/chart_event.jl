############################################################## Rhytmic EVENT ######################################################

chart = []

screen_scale = backend.viewport.screen.rect.dimensions
set_scale = 6

on_timestamp!(rhythm, 1) do
	bgcolors[backend] = WHITE
end

function set_scale(dim, scale)
	dim.x = scale
	dim.y = scale
end