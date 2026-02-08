-- iTerm2 Layout: 1 top full-width pane + 3 bottom equal-width panes
-- +----------------------------------+
-- |           Top Pane               |
-- +----------+----------+------------+
-- | Bottom 1 | Bottom 2 | Bottom 3   |
-- +----------+----------+------------+

tell application "iTerm"
	activate

	-- Create a new window
	create window with default profile

	tell current session of current tab of current window
		-- Split horizontally: creates top (current) and bottom pane
		set bottomSession to (split horizontally with default profile)
	end tell

	-- Now split the bottom pane into 3 vertical columns
	tell bottomSession
		set middleSession to (split vertically with default profile)
	end tell

	tell middleSession
		split vertically with default profile
	end tell
end tell
