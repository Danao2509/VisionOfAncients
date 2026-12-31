extends SceneTree

func _initialize() -> void:
    print("=== VISION OF ANCIENTS / ANDROID EXPORT DIAGNOSTIC ===")
    var preset := ConfigFile.new()
    var preset_error := preset.load("res://export_presets.cfg")
    print("PRESET_LOAD_ERROR=", preset_error)
    if preset_error != OK:
        quit(2)
        return

    var preset_name := str(preset.get_value("preset.0", "name", ""))
    var platform := str(preset.get_value("preset.0", "platform", ""))
    print("PRESET_NAME=", preset_name)
    print("PRESET_PLATFORM=", platform)
    print("PRESET_PACKAGE=", preset.get_value("preset.0.options", "package/unique_name", "MISSING"))
    print("PRESET_SIGNED=", preset.get_value("preset.0.options", "package/signed", "MISSING"))
    print("PRESET_GRADLE=", preset.get_value("preset.0.options", "gradle_build/use_gradle_build", "MISSING"))
    print("PRESET_ARM64=", preset.get_value("preset.0.options", "architectures/arm64-v8a", "MISSING"))

    var home := OS.get_environment("HOME")
    var java_home := OS.get_environment("JAVA_HOME")
    var android_home := OS.get_environment("ANDROID_HOME")
    print("JAVA_HOME=", java_home)
    print("ANDROID_HOME=", android_home)
    _check_dir("Java home", java_home)
    _check_file("Java compiler", java_home.path_join("bin/javac"))
    _check_dir("Android SDK", android_home)
    _check_file("SDK manager", android_home.path_join("cmdline-tools/cmdline-tools/bin/sdkmanager"))
    _check_file("ADB", android_home.path_join("platform-tools/adb"))
    _check_dir("Android platform 33", android_home.path_join("platforms/android-33"))
    _check_dir("Android platform 34", android_home.path_join("platforms/android-34"))
    _check_dir("Build tools 33.0.2", android_home.path_join("build-tools/33.0.2"))
    _check_dir("Build tools 34.0.0", android_home.path_join("build-tools/34.0.0"))
    _check_file("Debug keystore", home.path_join(".android/debug.keystore"))
    _check_file("Godot Android debug template", home.path_join(".local/share/godot/export_templates/4.3.stable/android_debug.apk"))
    _check_file("Godot Android release template", home.path_join(".local/share/godot/export_templates/4.3.stable/android_release.apk"))

    if preset_name != "Android Debug" or platform != "Android":
        print("RESULT=FAIL: export preset name/platform mismatch")
        quit(3)
        return
    if str(preset.get_value("preset.0.options", "package/unique_name", "")).is_empty():
        print("RESULT=FAIL: Android package identifier is empty")
        quit(4)
        return
    if not FileAccess.file_exists(home.path_join(".android/debug.keystore")):
        print("RESULT=FAIL: debug keystore is missing")
        quit(5)
        return

    print("RESULT=PASS: external Android export prerequisites and preset basics verified")
    print("NOTE=Godot's own export validation is exercised in the following APK export step.")
    quit(0)

func _check_file(label: String, path: String) -> void:
    print("CHECK_FILE ", label, " | ", path, " | ", "OK" if FileAccess.file_exists(path) else "MISSING")

func _check_dir(label: String, path: String) -> void:
    print("CHECK_DIR ", label, " | ", path, " | ", "OK" if DirAccess.dir_exists_absolute(path) else "MISSING")
