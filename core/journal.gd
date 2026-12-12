extends RefCounted

# Twin generations: keep a complete save available during a write or OS suspend.
var path: String
var serial := 0

func _init(prefix := "user://tide-v1") -> void:
	path = prefix

func save(game) -> bool:
	var f := FileAccess.open(path + str((serial+1)%2), FileAccess.WRITE)
	if not f: return false
	var bytes := var_to_bytes([serial+1,game.book,game.saves])
	var hash_ctx := HashingContext.new()
	hash_ctx.start(HashingContext.HASH_SHA256)
	hash_ctx.update(bytes)
	f.store_buffer(hash_ctx.finish())
	f.store_buffer(bytes)
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	if ok: serial += 1
	return ok

func restore(game) -> bool:
	for i in 2:
		var f := FileAccess.open(path+str(i), FileAccess.READ)
		if not f or f.get_length() < 36 or f.get_length() > 65536: continue
		var checksum := f.get_buffer(32)
		var bytes := f.get_buffer(f.get_length()-32)
		var hash_ctx := HashingContext.new()
		hash_ctx.start(HashingContext.HASH_SHA256)
		hash_ctx.update(bytes)
		if hash_ctx.finish() != checksum: continue
		var data = bytes_to_var(bytes)
		if data is Array and data.size() == 3 and data[0] > serial:
			serial = data[0]
			game.book.merge(data[1], true)
			game.saves = data[2]
	return serial > 0
