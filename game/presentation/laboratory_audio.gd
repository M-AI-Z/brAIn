extends RefCounted

## Original procedural audio. No downloaded or third-party sound asset is used.

const MIX_RATE := 22050


static func create_unlock_stream() -> AudioStreamWAV:
	return _create_stream(0.42, false, true)


static func create_ambience_stream() -> AudioStreamWAV:
	return _create_stream(4.0, true, false)


static func _create_stream(duration: float, should_loop: bool, unlock: bool) -> AudioStreamWAV:
	var sample_count := int(duration * MIX_RATE)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for sample_index in sample_count:
		var time := float(sample_index) / float(MIX_RATE)
		var value := _unlock_sample(time, duration) if unlock else _ambience_sample(time)
		var encoded := int(clampf(value, -1.0, 1.0) * 32767.0)
		if encoded < 0:
			encoded += 65536
		bytes[sample_index * 2] = encoded & 0xff
		bytes[sample_index * 2 + 1] = (encoded >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = bytes
	if should_loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = sample_count
	return stream


static func _unlock_sample(time: float, duration: float) -> float:
	var envelope := sin(PI * clampf(time / duration, 0.0, 1.0))
	var bell := sin(TAU * 523.25 * time) * 0.16 + sin(TAU * 659.25 * time) * 0.10
	var shimmer := sin(TAU * 1046.5 * time) * 0.035
	return (bell + shimmer) * envelope


static func _ambience_sample(time: float) -> float:
	var hum := sin(TAU * 55.0 * time) * 0.025 + sin(TAU * 82.41 * time) * 0.012
	var slow_pulse := (0.65 + 0.35 * sin(TAU * 0.25 * time))
	var instrument_glow := sin(TAU * 220.0 * time) * 0.004 * (0.5 + 0.5 * sin(TAU * 0.5 * time))
	return hum * slow_pulse + instrument_glow
