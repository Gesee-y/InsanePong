include(joinpath("..", "..", "AssetCrates.jl", "src", "AssetCrates.jl"))

using .AssetCrates
using WaveFlow

include(joinpath("..", "..", "Cruise.jl", "src", "Cruise.jl"))
include(joinpath("..", "..", "SDLOutdoors.jl", "src", "SDLOutdoors.jl"))
include(joinpath("..", "..", "SDLHorizons.jl", "src", "SDLHorizons.jl"))

using .Cruise
using .SDLOutdoors
using .SDLHorizons

# We create a new app
const app = CruiseApp()
const Close = Ref(false)
const assets = CrateManager()
bgcolors = app.render.other

AssetCrates.getmanager() = assets

include("audio.jl")
include("global.jl")
include("chart.jl")
include("paddles.jl")
include("ball.jl")

# Initialise SDL style window with a SDL renderer
const win = CreateWindow(SDLStyle, "Example", 640, 480)
const backend = InitBackend(SDLRender, GetStyle(win).window, 640/scale, 480/scale)
const screen = get_texture(backend.viewport.screen)
backend.viewport.screen.rect.dimensions.x = scale
backend.viewport.screen.rect.dimensions.y = scale

# We import our resource as an ImageCrate
img = @crate "..|assets|001.png"::ImageCrate

const player = PlayerPaddle(paddle_offset)
const ai = AIPaddle(window_size[1]-paddle_offset)
const ball = Ball()
const rhythm = RhythmChart()
ball.speed = 200
player.speed = 510
ai.speed = 510

include("chart_event.jl")

Cruise.EventNotifiers.connect(Rebounce) do p
	ai.dest = p[2]
	player.dest = p[1]
end
start!(audio)
play!(bgm)

shader = CRTDistortionShader(0.1,0.5,3)

@gameloop max_fps=60 begin
    Δ = LOOP_VAR.delta_seconds
    update_chart(rhythm,bgm)
	update!(backend,player,Δ)
	update!(backend,ai,Δ,window_size[2])
	update!(backend,ball,Δ,player,ai)
	ApplySDLShader(backend,screen,shader)
    #println("FPS: $(1/Δ)")

    app.ShouldClose && shutdown!()
end
