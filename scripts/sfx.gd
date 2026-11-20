## 合成游戏音效并管理背景音乐和低通滤波
## @keyword-en game-audio, sfx
## @keyword-cn 游戏音频, 游戏音效
class_name Sfx
extends Node
## 音效是程序合成的；背景音乐来自 art/music/（OpenGameArt 上的 CC0 曲目）。
## 音乐走单独的 Music 总线，总线上挂一个低通滤波器，紧张的时候把音乐压得像隔着水听。

## 程序合成音效的采样率
## @keyword-en sample-rate, sfx
## @keyword-cn 采样率, 游戏音效
const RATE := 22050
## 背景音乐：标题/结算用阴冷的氛围曲，对局中用工业节拍
## @keyword-cn 背景音乐, 曲目表
## @keyword-en background-music, track-list
const MUSIC := {
	"menu": preload("res://art/music/bleak_terminal.ogg"),
	"game": preload("res://art/music/omen.ogg"),
}
## 两首曲子的响度不一样（omen 很响），各自的播放音量让它们听起来差不多大，并且压在音效下面
## @keyword-en music-volume, sfx
## @keyword-cn 音乐音量, 游戏音效
const MUSIC_DB := {"menu": -8.0, "game": -15.0}
## 背景音乐独立使用的音频总线名称
## @keyword-en music-bus-name, sfx
## @keyword-cn 音乐总线名, 游戏音效
const MUSIC_BUS := "Music"
## 音乐正常播放时的低通截止频率
## @keyword-en open-cutoff, sfx
## @keyword-cn 正常截止频率, 游戏音效
const OPEN_HZ := 20000.0
## 音乐压闷时的低通截止频率
## @keyword-en muffled-cutoff, sfx
## @keyword-cn 压闷截止频率, 游戏音效
const MUFFLED_HZ := 450.0
## 音乐交叉淡入淡出的静音基准音量
## @keyword-en silent-volume, sfx
## @keyword-cn 静音音量, 游戏音效
const SILENT_DB := -40.0

var _rng := RandomNumberGenerator.new()
var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _music := ""
var _music_tween: Tween
var _lowpass: AudioEffectLowPassFilter
## 压低时额外降低的音量
var _duck_db := 0.0


## 合成全部音效并创建音乐总线和音效播放器池
## @keyword-en audio-ready, sfx
## @keyword-cn 音频初始化, 游戏音效
func _ready() -> void:
	_rng.seed = 1337
	_streams["punch"] = _to_stream(_punch())
	_streams["click"] = _to_stream(_click())
	_streams["rack"] = _to_stream(_rack())
	_streams["insert"] = _to_stream(_insert())
	_streams["item"] = _to_stream(_item())
	_streams["heal"] = _to_stream(_heal())
	_streams["deny"] = _to_stream(_deny())
	_streams["boost"] = _to_stream(_boost())
	_streams["cuff"] = _to_stream(_cuff())
	_streams["win"] = _to_stream(_win())
	_streams["lose"] = _to_stream(_lose())
	_streams["thud"] = _to_stream(_thud())
	_streams["tick"] = _to_stream(_tick())
	_streams["bonk"] = _to_stream(_bonk())
	# 行刑人（泰迪熊）挨打的「哎哟」：三套装扮的嗓音一个比一个低一点
	_streams["squeak1"] = _to_stream(_squeak(0.4, 1250.0))
	_streams["squeak2"] = _to_stream(_squeak(0.45, 980.0))
	_streams["squeak3"] = _to_stream(_squeak(0.5, 780.0))
	_streams["tada"] = _to_stream(_tada())
	_streams["whoosh"] = _to_stream(_whoosh())
	_streams["sparkle"] = _to_stream(_sparkle())
	_streams["tweet"] = _to_stream(_tweet())
	_build_music_bus()
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


## 选择空闲播放器播放指定音效并设置音量
## @keyword-en play-sound, sfx
## @keyword-cn 播放音效, 游戏音效
func play(sound: String, volume_db := 0.0) -> void:
	var player := _players[0]
	for p in _players:
		if not p.playing:
			player = p
			break
	player.stream = _streams[sound]
	player.volume_db = volume_db
	player.play()


## 退出时停掉音乐、放掉曲子，否则正在播放的 OGG 会在退出时报资源未释放
## @keyword-cn 停止音乐, 退出清理
## @keyword-en stop-music, exit-cleanup
func _exit_tree() -> void:
	stop_music()


## Music 总线（带低通滤波器）和音乐播放器
## @keyword-cn 音乐总线, 低通滤波器
## @keyword-en music-bus, lowpass-filter
func _build_music_bus() -> void:
	var bus := AudioServer.get_bus_index(MUSIC_BUS)
	if bus == -1:
		bus = AudioServer.bus_count
		AudioServer.add_bus(bus)
		AudioServer.set_bus_name(bus, MUSIC_BUS)
		AudioServer.set_bus_send(bus, "Master")
		AudioServer.add_bus_effect(bus, AudioEffectLowPassFilter.new())
	_lowpass = AudioServer.get_bus_effect(bus, 0)
	_lowpass.cutoff_hz = OPEN_HZ
	for track in MUSIC.values():
		(track as AudioStreamOggVorbis).loop = true
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = MUSIC_BUS
	_music_player.volume_db = SILENT_DB
	add_child(_music_player)


## 换背景音乐：旧的淡出、新的从头淡入，循环播放；已经在放同一首就不动
## @keyword-cn 播放音乐, 交叉淡入淡出
## @keyword-en play-music, crossfade
func play_music(track: String, fade := 1.2) -> void:
	if track == _music:
		return
	_music = track
	if _music_tween:
		_music_tween.kill()
	_music_tween = create_tween()
	if _music_player.playing:
		_music_tween.tween_property(_music_player, "volume_db", SILENT_DB, fade * 0.5)
	_music_tween.tween_callback(func() -> void:
		_music_player.stream = MUSIC[track]
		_music_player.play())
	_music_tween.tween_property(_music_player, "volume_db", MUSIC_DB[track] + _duck_db, fade)


## 停止背景曲和待执行的切歌，给教学语音留出空间。
## @keyword-en stop-background-music, narration-space
## @keyword-cn 停止背景音乐, 教学语音
func stop_music() -> void:
	if _music_tween:
		_music_tween.kill()
	_music = ""
	if _music_player:
		_music_player.stop()
		_music_player.stream = null
		_music_player.volume_db = SILENT_DB


## 把音乐压低成闷声（低通 + 降音量），用在扣扳机前那一下的紧张感；on 为 false 时恢复
## @keyword-cn 音乐压低, 低通滤波
## @keyword-en muffle-music, lowpass-duck
func muffle_music(on: bool, duration := 0.5) -> void:
	_duck_db = -5.0 if on else 0.0
	var to_hz := MUFFLED_HZ if on else OPEN_HZ
	var tw := create_tween().set_parallel()
	tw.tween_method(_set_cutoff.bind(_lowpass.cutoff_hz, to_hz), 0.0, 1.0, duration)
	if _music != "" and (not _music_tween or not _music_tween.is_running()):
		tw.tween_property(_music_player, "volume_db", MUSIC_DB[_music] + _duck_db, duration)


## 低通截止频率按对数插值，听起来扫得均匀
## @keyword-cn 截止频率, 对数插值
## @keyword-en cutoff-sweep, log-interpolation
func _set_cutoff(t: float, from_hz: float, to_hz: float) -> void:
	_lowpass.cutoff_hz = exp(lerpf(log(from_hz), log(to_hz), t))


## 归一化浮点采样并编码成单声道十六位音频
## @keyword-en samples-to-stream, sfx
## @keyword-cn 采样转音频, 游戏音效
func _to_stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	var peak := 0.0001
	for v in samples:
		peak = maxf(peak, absf(v))
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(samples[i] / peak * 0.9 * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream


## 按采样率创建指定时长的浮点采样缓冲区
## @keyword-en sample-buffer, sfx
## @keyword-cn 采样缓冲, 游戏音效
func _buffer(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * RATE))
	return out


## 生成一个正负一之间的随机噪声采样
## @keyword-en noise-sample, sfx
## @keyword-cn 噪声采样, 游戏音效
func _noise() -> float:
	return _rng.randf_range(-1.0, 1.0)


## 金属撞击声：一小段噪声加一个快速衰减的音调
## @keyword-en metal-clack, sfx
## @keyword-cn 金属撞击, 游戏音效
func _clack(t: float, freq: float) -> float:
	if t < 0.0:
		return 0.0
	return _noise() * exp(-t * 260.0) * 0.7 + sin(TAU * freq * t) * exp(-t * 60.0) * 0.35


## 合成拳套弹簧弹出时滑动的音高和短促机械声。
## @keyword-en spring-sound, punch-sound
## @keyword-cn 弹簧音效, 出拳音效
func _punch() -> PackedFloat32Array:
	var out := _buffer(0.34)
	for i in out.size():
		var t := float(i) / RATE
		var twang := sin(TAU * (270.0 * t + 65.0 * (1.0 - exp(-t * 12.0)) / 12.0))
		out[i] = twang * exp(-t * 13.0) * 0.65 + _clack(t, 420.0) * 0.35
	return out


## 合成空包弹击发时的机械咔嗒声
## @keyword-en blank-click, sfx
## @keyword-cn 空弹咔嗒, 游戏音效
func _click() -> PackedFloat32Array:
	var out := _buffer(0.15)
	for i in out.size():
		var t := float(i) / RATE
		out[i] = _clack(t, 2400.0) + sin(TAU * 900.0 * t) * exp(-t * 50.0) * 0.2
	return out


## 合成泵动护木往返拉动的机械声
## @keyword-en rack-sound, sfx
## @keyword-cn 拉栓音效, 游戏音效
func _rack() -> PackedFloat32Array:
	var out := _buffer(0.35)
	var lp := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var n := _noise()
		lp += 0.2 * (n - lp)
		var slide := (n - lp) * 0.12 if t > 0.03 and t < 0.15 else 0.0
		out[i] = _clack(t, 1300.0) + _clack(t - 0.17, 1000.0) + slide
	return out


## 合成一发子弹装入枪中的短促声
## @keyword-en insert-sound, sfx
## @keyword-cn 装弹音效, 游戏音效
func _insert() -> PackedFloat32Array:
	var out := _buffer(0.09)
	for i in out.size():
		out[i] = _clack(float(i) / RATE, 1800.0)
	return out


## 合成拿起道具时的提示音
## @keyword-en item-sound, sfx
## @keyword-cn 道具音效, 游戏音效
func _item() -> PackedFloat32Array:
	var out := _buffer(0.2)
	for i in out.size():
		var t := float(i) / RATE
		var f := 520.0 if t < 0.07 else 780.0
		out[i] = sin(TAU * f * t) * exp(-t * 14.0)
	return out


## 合成恢复生命时的上行提示音
## @keyword-en heal-sound, sfx
## @keyword-cn 回血音效, 游戏音效
func _heal() -> PackedFloat32Array:
	var out := _buffer(0.4)
	for i in out.size():
		var t := float(i) / RATE
		out[i] = sin(TAU * (400.0 + 600.0 * t) * t) * sin(PI * t / 0.4)
	return out


## 合成道具无法使用时的提示音
## @keyword-en deny-sound, sfx
## @keyword-cn 拒绝音效, 游戏音效
func _deny() -> PackedFloat32Array:
	var out := _buffer(0.2)
	for i in out.size():
		var t := float(i) / RATE
		out[i] = signf(sin(TAU * 140.0 * t)) * 0.5 * exp(-t * 8.0)
	return out


## 合成装上大号拳套时的两声扣合。
## @keyword-en glove-swap-sound, double-click
## @keyword-cn 换拳套音效, 双重扣合
func _boost() -> PackedFloat32Array:
	var out := _buffer(0.24)
	for i in out.size():
		var t := float(i) / RATE
		out[i] = _clack(t, 470.0) * 0.65 + _clack(t - 0.09, 690.0)
	return out


## 合成手铐合拢的金属声
## @keyword-en cuff-sound, sfx
## @keyword-cn 手铐音效, 游戏音效
func _cuff() -> PackedFloat32Array:
	var out := _buffer(0.45)
	for i in out.size():
		var t := float(i) / RATE
		var ring := sin(TAU * 1800.0 * t) + 0.6 * sin(TAU * 2710.0 * t) + 0.4 * sin(TAU * 3930.0 * t)
		out[i] = ring * exp(-t * 14.0) * 0.4 + _clack(t, 2200.0)
	return out


## 合成胜利时的上行旋律
## @keyword-en win-sound, sfx
## @keyword-cn 胜利音效, 游戏音效
func _win() -> PackedFloat32Array:
	var out := _buffer(0.9)
	var notes := [330.0, 415.3, 493.9]
	for i in out.size():
		var t := float(i) / RATE
		var k := mini(int(t / 0.22), notes.size() - 1)
		var lt := t - k * 0.22
		out[i] = sin(TAU * notes[k] * t) * exp(-lt * 5.0)
	return out


## 输了：「哇——哇——哇——哇——」四个往下走的音，最后一个拖长带颤音（伤心长号）
## @keyword-cn 伤心长号, 失败音效
## @keyword-en sad-trombone, lose-sound
func _lose() -> PackedFloat32Array:
	var out := _buffer(2.2)
	var notes := [392.0, 370.0, 349.2, 329.6]
	var phase := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var k := mini(int(t / 0.4), notes.size() - 1)
		var lt := t - k * 0.4
		var f: float = notes[k] * (1.0 + (0.02 * sin(TAU * 6.0 * lt) if k == notes.size() - 1 else 0.0))
		phase = fmod(phase + f / RATE, 1.0)
		var env := minf(lt / 0.04, 1.0) * (exp(-lt * 1.2) if k == notes.size() - 1 else maxf(0.0, 1.0 - lt / 0.38))
		# 方波加一点二次谐波，像铜管乐器
		out[i] = (signf(sin(TAU * phase)) * 0.35 + sin(TAU * phase * 2.0) * 0.3) * env
	return out


## 合成道具落桌时的低沉碰撞声
## @keyword-en thud-sound, sfx
## @keyword-cn 落桌音效, 游戏音效
func _thud() -> PackedFloat32Array:
	var out := _buffer(0.18)
	for i in out.size():
		var t := float(i) / RATE
		out[i] = sin(TAU * (140.0 - 200.0 * t) * t) * exp(-t * 30.0) + _noise() * exp(-t * 200.0) * 0.4
	return out


## 倒计时最后 10 秒的滴答：很短的高频咔嗒 + 一点木头共鸣
## @keyword-cn 倒计时滴答, 钟表声
## @keyword-en tick-sound, clock-sound
func _tick() -> PackedFloat32Array:
	var out := _buffer(0.08)
	for i in out.size():
		var t := float(i) / RATE
		out[i] = _clack(t, 3200.0) * 0.6 + sin(TAU * 1100.0 * t) * exp(-t * 90.0) * 0.5
	return out


## 卡通的「咚」：一个从高往低急滑的音调（像敲在玩具上），加一下很短的木头敲击
## @keyword-cn 卡通撞击, 中弹声
## @keyword-en cartoon-bonk, hit-sound
func _bonk() -> PackedFloat32Array:
	var out := _buffer(0.35)
	var phase := 0.0
	for i in out.size():
		var t := float(i) / RATE
		phase = fmod(phase + (180.0 + 700.0 * exp(-t * 18.0)) / RATE, 1.0)
		out[i] = sin(TAU * phase) * exp(-t * 9.0) + _clack(t, 900.0) * 0.5
	return out


## 泰迪熊的「哎哟」：像捏了一下发声玩具——音调先往上一挑再往下落，带一点颤音和气声
## @keyword-cn 哎哟声, 玩具吱声
## @keyword-en squeak-ouch, toy-squeak
func _squeak(seconds: float, pitch: float) -> PackedFloat32Array:
	var out := _buffer(seconds)
	var phase := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var k := t / seconds
		var bend := 1.0 + 0.35 * sin(PI * minf(k * 1.6, 1.0)) - 0.25 * k
		var f := pitch * bend * (1.0 + 0.03 * sin(TAU * 11.0 * t))
		phase = fmod(phase + f / RATE, 1.0)
		var tone := sin(TAU * phase) + 0.25 * sin(TAU * phase * 2.0) + 0.08 * _noise()
		out[i] = tone * minf(t / 0.015, 1.0) * pow(1.0 - k, 1.2)
	return out


## 换装完成的「当当当——当！」：C 大调的分解和弦往上走，最后一个音拖长
## @keyword-cn 当当当, 换装完成
## @keyword-en tada-fanfare, costume-done
func _tada() -> PackedFloat32Array:
	var out := _buffer(1.1)
	var notes := [523.3, 659.3, 784.0, 1046.5]
	for i in out.size():
		var t := float(i) / RATE
		var k := mini(int(t / 0.11), notes.size() - 1)
		var lt := t - k * 0.11
		var f: float = notes[k]
		var env := exp(-lt * (2.5 if k == notes.size() - 1 else 9.0))
		out[i] = (sin(TAU * f * t) + 0.35 * signf(sin(TAU * f * t)) * 0.5 + 0.2 * sin(TAU * f * 2.0 * t)) * env
	return out


## 换装开始的魔法「咻——」：一团噪声的音调从低扫到高再落下，叠一点闪烁的高音
## @keyword-cn 魔法咻声, 换装开始
## @keyword-en magic-whoosh, costume-start
func _whoosh() -> PackedFloat32Array:
	var out := _buffer(0.9)
	var low := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var k := t / 0.9
		var cut := 0.02 + 0.5 * sin(PI * k)
		low += cut * (_noise() - low)
		var shimmer := sin(TAU * (1800.0 + 1600.0 * k) * t) * 0.15 * sin(PI * k)
		out[i] = (low * 1.4 + shimmer) * sin(PI * k)
	return out


## 新装扮弹出来时的「叮叮叮」：几下错开的高音铃声（五声音阶里随机挑的音）
## @keyword-cn 叮叮铃声, 闪亮
## @keyword-en sparkle-chime, twinkle-sound
func _sparkle() -> PackedFloat32Array:
	var out := _buffer(0.9)
	var pitches := [1318.5, 1568.0, 1760.0, 2093.0, 2349.3, 2637.0]
	var hits := []
	for k in 7:
		hits.append([k * 0.08 + _rng.randf_range(0.0, 0.03), pitches[_rng.randi_range(0, pitches.size() - 1)]])
	for i in out.size():
		var t := float(i) / RATE
		var v := 0.0
		for h in hits:
			var lt: float = t - h[0]
			if lt >= 0.0:
				v += sin(TAU * h[1] * lt) * exp(-lt * 9.0) + 0.3 * sin(TAU * h[1] * 2.7 * lt) * exp(-lt * 20.0)
		out[i] = v
	return out


## 晕乎乎的「啾啾」：小鸟叫似的高音往上滑两下，重复三次
## @keyword-cn 小鸟啾啾, 晕眩声
## @keyword-en dizzy-tweet, bird-chirp
func _tweet() -> PackedFloat32Array:
	var out := _buffer(1.0)
	var phase := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var lt := fmod(t, 0.16)
		var on := lt < 0.09 and t < 0.96
		var f := 2200.0 + 1400.0 * (lt / 0.09)
		phase = fmod(phase + f / RATE, 1.0)
		out[i] = sin(TAU * phase) * (sin(PI * lt / 0.09) if on else 0.0) * (1.0 - t)
	return out
