############################################################## Rhytmic EVENT ######################################################

chart = []

screen_scale = backend.viewport.screen.rect.dimensions
set_scale(screen_scale, 15)

screen_anim = RAnimation(@animationframe 0 => 15 1 => 4 LinearTransition() EaseOut{2}(); loop=1)

on_timestamp!(rhythm, 0.5) do
	bind_track!(tracks, :sx, screen_anim, screen_scale, 1)
	bind_track!(tracks, :sy, screen_anim, screen_scale, 2)
	ReAnimation.play!(tracks)
	#bgcolors[backend] = WHITE
end