extends Node
var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var sample_rate := 22050.0
var sample_clock := 0.0
var beat_clock := 0.0
var bpm := 96.0
var station := 0

func _ready() -> void:
    player = AudioStreamPlayer.new()
    var stream := AudioStreamGenerator.new()
    stream.mix_rate = sample_rate
    stream.buffer_length = 0.3
    player.stream = stream
    add_child(player)

func start_radio(index: int = 0) -> void:
    station = posmod(index, 3)
    if not player.playing:
        player.play()
    playback = player.get_stream_playback() as AudioStreamGeneratorPlayback

func stop_radio() -> void:
    player.stop()
    playback = null

func next_station() -> void:
    start_radio(station + 1)

func _process(_delta: float) -> void:
    if playback == null:
        return
    for i in playback.get_frames_available():
        var beat_len: float = 60.0 / bpm
        var step: int = int(floor(beat_clock / (beat_len * 0.5))) % 16
        var roots: Array[float] = [55.0, 65.41, 73.42]
        var notes: Array[float] = [1.0, 1.0, 1.5, 1.0, 1.25, 1.0, 1.5, 2.0]
        var root: float = roots[station]
        var note: float = notes[int(step / 2)]
        var kick: float = 0.0
        if step % 4 == 0 and fposmod(beat_clock, beat_len * 0.5) < 0.035:
            kick = 0.18
        var sample: float = sin(TAU * root * note * sample_clock) * 0.12 + sin(TAU * root * 0.5 * sample_clock) * 0.14 + kick
        playback.push_frame(Vector2(sample, sample))
        sample_clock += 1.0 / sample_rate
        beat_clock += 1.0 / sample_rate
