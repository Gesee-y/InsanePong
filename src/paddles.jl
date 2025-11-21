#######################################################################################################################
################################################### PADDLE MANAGEMENT #################################################
#######################################################################################################################

abstract type PaddleType end

struct PlayerType <: PaddleType end
struct AIType <: PaddleType end

########################################################## CORE #######################################################

mutable struct Paddle{T} 
	rect::Rect2D{Float32}
	speed::Int
	color::iRGBA
	dest::Float32
	current_flashing::Float32

	## Constructor

	Paddle{T}(x=20,y=200) where T <: PaddleType = new{T}(Rect2Df(x,y,10,60), 3, GRAY,y,0)
end

const PlayerPaddle = Paddle{PlayerType}
const AIPaddle = Paddle{AIType}

###################################################### FUNCTIONS ######################################################

get_velocity() = IsKeyPressed(win, DOWN) - IsKeyPressed(win, UP)

"""
    get_best_position(pos,d, paddle::Paddle)

For a given velocity `d` and initial position `pos`, return the position at which the AI will intercept the ball.
"""
function get_best_position(pos,d, x)
	pd = pos+d
	m = (pd.y - pos.y)/(pd.x - pos.x)
	c = pos.y - m*pos.x
	y = m*x + c

	return y
end

move!(p::PlayerPaddle,Δ::Float32) = (p.rect.origin.y += get_velocity()*p.speed*Δ)
function move!(p::AIPaddle,Δ::Float32)
	vel = sign(p.dest-p.rect.y)*p.speed*Δ
	y = p.rect.y
	if (sign(vel) == sign(p.dest - (y+vel)))
		p.rect.origin.y += sign(p.dest-p.rect.y)*p.speed*Δ

	end
end

function draw!(backend,p::Paddle)
	w = p.rect.w/scale
	x = p.rect.x/scale
	h = p.rect.h/scale
	y = p.rect.y/scale
	yh = y + h-1
    r = x > (paddle_offset + 20) ? (x:(x+(w/2))) : (x+w:-1:(x+(w/2)))

    x > (paddle_offset + 20) ? 
        DrawRect2D(backend,PURPLE,Rect2Df(x+w/2,y,w/2,h)) : 
        DrawRect2D(backend,PURPLE, Rect2Df(x,y,w/2,h))
	for i in eachindex(r)
		flash = floor(p.current_flashing)
		color = (i == flash || i-1 == flash || i-2 == flash|| i-3 == flash || i-4 == flash|| i-5 == flash) ? 
		    (p.current_flashing+=0.25;YELLOW) : 
		    p.color
		DrawLine2D(backend, color, Vec2f(r[i], y), Vec2f(r[i], yh),1)
	end
end
function update!(backend,p::Paddle,Δ::Float32, limit=480)
	move!(p,Δ)
	p.rect.origin.y = clamp(p.rect.origin.y, 0, limit-p.rect.h)
	draw!(backend, p)
end