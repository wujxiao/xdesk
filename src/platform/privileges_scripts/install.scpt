on run {daemon_file, agent_file, user, config_project}

  set prefs_subdir to "/Library/Preferences/com.carriez." & config_project & "/"
  set prefs_dir to "/Users/" & user & prefs_subdir
  set root_prefs_dir to quoted form of ("/var/root" & prefs_subdir)
  set prefs_toml to quoted form of (prefs_dir & "RustDesk.toml")
  set prefs2_toml to quoted form of (prefs_dir & "RustDesk2.toml")

  set sh1 to "echo " & quoted form of daemon_file & " > /Library/LaunchDaemons/com.carriez.RustDesk_service.plist && chown root:wheel /Library/LaunchDaemons/com.carriez.RustDesk_service.plist;"

  set sh2 to "echo " & quoted form of agent_file & " > /Library/LaunchAgents/com.carriez.RustDesk_server.plist && chown root:wheel /Library/LaunchAgents/com.carriez.RustDesk_server.plist;"

  set sh3 to "mkdir -p -m 700 " & root_prefs_dir & " && cp -rf " & prefs_toml & " " & root_prefs_dir & ";"

  set sh4 to "cp -rf " & prefs2_toml & " " & root_prefs_dir & ";"

  set sh5 to "launchctl bootout system/com.carriez.RustDesk_service 2>/dev/null || launchctl unload -w /Library/LaunchDaemons/com.carriez.RustDesk_service.plist 2>/dev/null || true; launchctl bootstrap system /Library/LaunchDaemons/com.carriez.RustDesk_service.plist 2>/dev/null || launchctl load -w /Library/LaunchDaemons/com.carriez.RustDesk_service.plist;"

  set sh to sh1 & sh2 & sh3 & sh4 & sh5

  do shell script sh with prompt "APP_DISPLAY_NAME wants to install daemon and agent" with administrator privileges
end run
