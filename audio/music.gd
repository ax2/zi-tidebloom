extends Node

# A small pentatonic glass instrument. Voices can overlap without cutting tails.
var voices: Array = []
var cursor := 0
var enabled := true:
	set(on):
		enabled=on
		if not on:
			for voice in voices: voice.stop()
var notes: Array = []

func _ready():
	for pitch in [329.63,392.0,440.0,523.25,659.25,783.99]:
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = 22050
		var bytes := PackedByteArray()
		bytes.resize(33076)
		for i in 16538:
			var t := float(i)/wav.mix_rate
			var phase: float = pitch*TAU*t
			var level := minf(1,t*120)*exp(-7*t)*minf(1,(0.75-t)*40)
			var sample := (sin(phase)+0.26*sin(phase*2.002)+0.1*sin(phase*3.012))*level
			bytes.encode_s16(i*2,int(sample*5600))
		wav.data=bytes
		notes.append(wav)
		var v := AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)

func note(id: int):
	if not enabled or voices.is_empty(): return
	var voice: AudioStreamPlayer = voices[cursor]
	cursor=(cursor+1)%voices.size()
	voice.stream=notes[id]
	voice.play()
	if id>=4:
		get_tree().create_timer(0.105).timeout.connect(note.bind(id-2))
