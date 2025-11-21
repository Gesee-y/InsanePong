include(joinpath("..", "..", "Horizons.jl", "src", "CRHorizons.jl"))
include(joinpath("..", "..", "AssetCrates.jl", "src", "AssetCrates.jl"))

using .CRHorizons
using .AssetCrates

include(joinpath("..", "..", "Cruise.jl", "src", "Cruise.jl"))
include(joinpath("..", "..", "SDLOutdoors.jl", "src", "SDLOutdoors.jl"))
include(joinpath("..", "..", "SDLHorizons.jl", "src", "SDLHorizons.jl"))

using .Cruise
using .SDLOutdoors
using .SDLHorizons

# We create a new app
const app = CruiseApp()
const Close = Ref(false)
od = ODApp()

# Initialise SDL style window with a SDL renderer
win = CreateWindow(od, SDLStyle, "Example", 640, 480)
backend = InitBackend(SDLRender, GetStyle(win).window)
assets = CrateManager()

AssetCrates.getmanager() = assets
CreateViewport(backend, 640, 480)

Outdoors.connect(NOTIF_QUIT_EVENT) do
	Close[] = true
end

# We import our resource as an ImageCrate
img = @crate "..|assets|001.png"::ImageCrate

# Then we define our bindings
@InputMap UP("UP", "W")
@InputMap LEFT("LEFT", "A")
@InputMap DOWN("DOWN", "S")
@InputMap RIGHT("RIGHT", "D")

# We create a new renderable object

texture = Texture(backend, img)

pos = Vec2f(0,0)

# Our game loop. It update events and render for us. Once the window will be closed, it will stop.
@gameloop app begin
	EventLoop(od, SDLStyle)
    pos.x += IsKeyPressed(win, RIGHT) - IsKeyPressed(win, LEFT)
    pos.y += IsKeyPressed(win, DOWN) - IsKeyPressed(win, UP)
    DrawTexture2D(backend, texture, Rect2Df(pos...,1,1))
    
    SetDrawColor(backend, WHITE)
    ClearViewport(backend)
    UpdateRender(backend)
    #println(LOOP_VAR.delta_seconds) # LOOP_VAR contain the internal data of our loop

    Close[] && shutdown!()
end
