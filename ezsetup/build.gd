extends SceneTree

func _init() -> void:
	var error = DirAccess.open("res://ezsetup").make_dir("build")
	if error and error != ERR_ALREADY_EXISTS:
		print("Could not open directory (errno %d)" % error)
		quit(1)

	var zip = ZIPPacker.new()
	error = zip.open("res://ezsetup/build/modloader-ezsetup.zip")
	if error:
		print("Could not open zip (errno %d)" % error)
		quit(1)

	for fn in ["mod_boot.gd", "override.cfg", "modloader.pck"]:
		write_zip_checked(zip, "res://ezsetup/dist/%s" % fn, fn)

	write_zip_checked(zip, "res://LICENSE", "godot-mod-loader.LICENSE")

	print("Successfully created mod loader build!")

	zip.close()
	quit(0)

func write_zip_checked(zip: ZIPPacker, fsname: String, zipname: String):
	var bytes = FileAccess.get_file_as_bytes(fsname)
	var error = FileAccess.get_open_error()
	if error:
		print("Could not open file '%s' (errno %d)" % [zipname, error])
		quit(1)

	error = zip.start_file(zipname)
	if error:
		print("Could not open file '%s' in zip (errno %d)" % [zipname, error])
		quit(1)

	error = zip.write_file(bytes)
	if error:
		print("Could not write file '%s' to zip (errno %d)" % [zipname, error])
		quit(1)

	error = zip.close_file()
	if error:
		print("Could not close file '%s' in zip (errno %d)" % [zipname, error])
		quit(1)
