#######################################################################################################################
######################################################## GAME BALL ####################################################
#######################################################################################################################


########################################################## CORE #######################################################

mutable struct Ball
	rect::Rect2D{Float32}
	velocity::Vec2{Float32}
	speed::Float32
	color::iRGBA
	dir::Vec2{Int}
	cooldown::Int

	## Constructor

	Ball(x=300,y=200,initial_vel=Vec2{Float32}(2,3)) = new(Rect2Df(x,y,10,10),initial_vel, 1,BLACK, 
		Vec2{Int}(sign(initial_vel.x), sign(initial_vel.y)),0)
end

####################################################### FUNCTIONS ######################################################

# The ball is in a fact a rectangle but we draw it as a circle.
function draw!(backend,b::Ball)
	r = b.rect
	DrawCircle2D(backend,b.color, Vec2f(r.x/scale, r.y/scale), r.h÷(2*scale);priority=1,filled=true)
end
function update!(backend,b::Ball,Δ, paddles...)
	b.rect.origin += b.velocity*b.speed*Δ
	if b.cooldown <= 0 
		check_collision(b,paddles)
		for p in paddles
			check_paddle_collision(b,p)
		end
	end
	draw!(backend,b)
	b.cooldown >= 0 && (b.cooldown -= 1)
end

function check_collision(b,paddles)
    pos = b.rect.origin
	if pos.x > window_size.x || pos.x < 0
		pos.x = clamp(pos.x, 0, window_size.x)
		b.dir.x = -b.dir.x
		b.velocity = vreflect(b.velocity, iVec2{Int}(b.dir.x, 0))
		b.cooldown = 2

		WallTouched.emit = pos.x
	end
	if pos.y > window_size.y || pos.y < 0
		pos.y = clamp(pos.y, 0, window_size.y)
		b.dir.y = -b.dir.y
		b.velocity = vreflect(b.velocity, iVec2{Int}(0, -b.dir.y))
		b.cooldown = 2
		for p in paddles
		    p.dest = get_best_position(pos, b.velocity, p.rect.x)
		end
	end
end

function check_paddle_collision(b,p)
	pos = b.rect.origin
	if overlapping(b.rect, p.rect)
		dir = get_velocity()==0 ? 1 : -get_velocity()
		b.velocity = vreflect(b.velocity, iVec2{Int}(dir,0))
		b.cooldown = 2
		p.current_flashing = 1
		#PlaySound(paddle_ball_sfx)
    end
end