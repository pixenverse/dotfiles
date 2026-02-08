#!/usr/bin/env python3

import iterm2


def get_screen_frame():
    """Get the visible screen frame dimensions."""
    try:
        from AppKit import NSScreen
        screen = NSScreen.mainScreen().visibleFrame()
        return (int(screen.origin.x), int(screen.origin.y),
                int(screen.size.width), int(screen.size.height))
    except ImportError:
        import subprocess
        output = subprocess.check_output(
            ['osascript', '-e',
             'tell application "Finder" to get bounds of window of desktop'],
            text=True
        ).strip()
        bounds = [int(b.strip()) for b in output.split(',')]
        return (bounds[0], bounds[1],
                bounds[2] - bounds[0], bounds[3] - bounds[1])


async def apply_layout(window):
    """Apply full-width + split layout to a window."""
    x, y, width, height = get_screen_frame()

    await window.async_set_frame(iterm2.Frame(
        iterm2.Point(x, y),
        iterm2.Size(width, height)
    ))

    session = window.current_tab.current_session

    # Split horizontally: top (full width) and bottom
    bottom = await session.async_split_pane(vertical=False)

    # Split bottom into 3 equal vertical panes
    middle = await bottom.async_split_pane(vertical=True)
    await middle.async_split_pane(vertical=True)


async def main(connection):
    app = await iterm2.async_get_app(connection)
    processed_windows = set()

    # Apply layout to the current window on startup
    window = app.current_terminal_window
    if window is not None:
        processed_windows.add(window.window_id)
        await apply_layout(window)

    # Keep running and monitor for new windows via new session creation
    async with iterm2.NewSessionMonitor(connection) as mon:
        while True:
            session_id = await mon.async_get()

            # Find the window that contains this new session
            window = None
            for w in app.terminal_windows:
                for tab in w.tabs:
                    for s in tab.sessions:
                        if s.session_id == session_id:
                            window = w
                            break
                    if window:
                        break
                if window:
                    break

            # Only apply layout to fresh, unprocessed windows (1 tab, 1 session)
            if (window is not None
                    and window.window_id not in processed_windows
                    and len(window.tabs) == 1
                    and len(window.tabs[0].sessions) == 1):
                processed_windows.add(window.window_id)
                await apply_layout(window)


iterm2.run_forever(main)
