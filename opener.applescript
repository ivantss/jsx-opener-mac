on run
	-- Launched without a file: do nothing.
end run

on open theFiles
	set appPath to POSIX path of (path to me)
	set runner to appPath & "Contents/Resources/jsx-run.sh"
	repeat with f in theFiles
		set p to POSIX path of f
		do shell script "/bin/bash " & quoted form of runner & " " & quoted form of p
	end repeat
end open
