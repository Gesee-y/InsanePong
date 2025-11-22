struct RhythmEvent
    t::Float64
    action::Function
end

mutable struct RhythmChart
    events::Vector{RhythmEvent}
    cursor::Int

    ## Constructor

    RhythmChart() = new(RhythmEvent[], 1)
end

####################################################### FUNCTIONS ######################################################

function on_timestamp!(f, rc::RhythmChart, t)
    ev = RhythmEvent(t, f)
    push!(rc.events, ev)
end

function update_chart(chart::RhythmChart, bgm)
    time = get_audio_pos(bgm)

    while chart.cursor <= length(chart.events) &&
        chart.events[chart.cursor].t <= time

        chart.events[chart.cursor].action()
        chart.cursor += 1
    end
end