extends Node
const RATE=24000
var rng=RandomNumberGenerator.new()
var bank={}
var air
var engine
var master=.5
var active=false
var timer=0.

func setup():
	rng.seed=515
	for name0 in ["plug","pull","lift","drop","ui","sale","rare","item","error","zoom","step"]:
		bank[name0]=synthesize(name0,.65)
	bank["intro"]=synthesize("intro",3.42)
	air=play_stream(synthesize("rain",7.,true))
	engine=play_stream(synthesize("motor",4.,true))
	engine.volume_db=-70.

func apply(settings):
	master=settings.volume
	air.volume_db=linear_to_db(maxf(.00001,settings.rain*master))

func _process(dt):
	timer+=dt
	if engine:
		engine.volume_db=move_toward(engine.volume_db,linear_to_db(maxf(.00001,master*(.76 if active else .12))),dt*41.)

func play_stream(stream):
	var p=AudioStreamPlayer.new()
	p.stream=stream
	add_child(p)
	p.play()
	return p

func fx(name0):
	if master<.001:return
	if name0=="item":
		if timer<.28:return
		timer=.0
	var p=play_stream(bank[name0])
	p.volume_db=linear_to_db(master)
	p.pitch_scale=rng.randf_range(.952,1.055)
	p.finished.connect(p.queue_free)

func synthesize(what,duration,looped=false):
	var wave=AudioStreamWAV.new()
	wave.mix_rate=RATE
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	var frames=int(duration*RATE)
	wave.stereo=what=="rain"
	var data=PackedByteArray()
	data.resize(frames*(4 if wave.stereo else 2))
	var low=.0
	var slow=.0
	var low2=.0
	var hit=.0
	var freq=0.
	for i in frames:
		var t=float(i)/RATE
		var noise=rng.randf_range(-1.,1.)
		low=lerpf(low,noise,.24)
		low2=lerpf(low2,rng.randf_range(-1.,1.),.24)
		slow=lerpf(slow,low,.031)
		var x=.0
		var y=.0
		var r=t*TAU
		match what:
			"rain":
				if rng.randf()<.0018:
					hit=rng.randf_range(.009,.058)
					freq=rng.randf_range(480.,2300.)
				hit*=.993
				var drip=sin(r*freq)*hit
				x=low*.118+slow*.32+drip
				y=low2*.118+slow*.32-drip*.58
			"intro":
				for j in 5:
					var v=t-[.04,.38,.73,.92,1.14][j]
					if v>0.:
						var phase=v*TAU*[82.407,246.94,493.88,739.99,1244.51][j]
						x+=(sin(phase)+sin(phase*1.003)*.44)*.087*(1.-exp(-v*18.))*exp(-v*(1.12+.32*j))
				x+=.09*slow*exp(-absf(t-1.11)*4.)
			"motor":x=(sin(r*58.)*.042+sin(r*116.)*.012+sin(r*175.)*.009)*(.92+.08*sin(r*.5))+slow*.046
			"plug","pull":
				var a=t-.042 if t>.042 else t
				x=(noise*.25+sin(a*TAU*697.)*.39+sin(a*TAU*201.)*.35)*exp(-a*177.)
				x+=.117*sin(r*(1070. if what=="plug" else 503.))*exp(-19.*t)
			"lift","drop":
				x=(slow*.47+low*.1)*exp(-12.*t)+sin(r*(96.-49.*t))*.56*exp(-t*(38. if what=="drop" else 70.))
			"ui":x=(sin(r*726.)+.2*sin(r*1452.))*.17*exp(-47.*t)
			"error":x=.15*sin(r*143.)*exp(-14.*t)
			"sale","rare":
				for j in 3:
					var v=t-.065*j
					if v>0:x+=sin(v*TAU*[659.,831.,988.][j])*.14*exp(-11.*v)
			"item":x=(sin(r*974.)+.4*sin(r*1582.))*.052*exp(-18.*t)
			"step":x=(low*.048+sin(r*(76.-44.*t))*.124)*exp(-23.*t)
			"zoom":x=(low*.042+slow*.19)*sin(t*PI/duration)
		var fade=clampf(minf(t,duration-t)*400.,0.,1.)
		if looped and not wave.stereo:fade=1.
		var p=i*(4 if wave.stereo else 2)
		data.encode_s16(p,int(clampf(x*fade,-1.,1.)*32767))
		if wave.stereo:data.encode_s16(p+2,int(y*fade*32767))
	wave.data=data
	if looped:
		wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wave.loop_end=frames
	return wave


func stop_all():
	for p in get_children():
		p.stop()
		p.stream=null
	bank.clear()

func _exit_tree():
	stop_all()
