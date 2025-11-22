######################################################### Audio utilities ########################################################
function init_audio()
	sys = init_waves()
	boss = create_bus("master")
	group = create_group("main")
	push!(sys.buses, boss)
	add_to_bus!(boss,group)

	return sys
end

const audio = init_audio()

WaveFlow.load_audio(c::AudioCrate, id="";group_id="main")= begin
    src = AudioSource(c.data, c.rate, id)
    add_to_group!(audio.buses[1].groups[1], src)
    return src
end
WaveFlow.load_audio(c::AudioStreamCrate, id="") = begin
    app = CruiseApp()
    src = StreamingAudioSource(c.path, c.samplerate, c.channels, c.frames, id)
    add_to_group!(audio.buses[1].groups[1], src)
    return src
end

get_audio_pos(bgm) = WaveFlow.sample_position(bgm)/audio.sample_rate