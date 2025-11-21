#######################################################################################################################
####################################################### GLOBAL DATA ###################################################
#######################################################################################################################


########################################################## CORE #######################################################

const window_size = iVec2(640, 480)
const scale = 1
const paddle_offset = 30
const gameover = Ref(false)
const gamewon = Ref(false)

@InputMap UP("UP", "W")
@InputMap LEFT("LEFT", "A")
@InputMap DOWN("DOWN", "S")
@InputMap RIGHT("RIGHT", "D")

@Notifyer WallTouched(pos::Float32)
@Notifyer Rebounce(pos::Tuple)

Cruise.EventNotifiers.connect(WallTouched) do x
    x >= window_size.x && (gamewon[] = true)
    x <= 0 && (gameover[] = true)
end

const app = CruiseApp()
const bgm = load_audio(@crate "..|snd|bad_apple.ogg"::AudioStreamCrate)
#const paddle_ball_sfx = @crate "..|snd|ping.mp3"::SoundCrate

####################################################### FUNCTIONS ######################################################
