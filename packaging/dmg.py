# Settings for dmgbuild (https://dmgbuild.readthedocs.io). Used by packaging/release.sh.
app = defines["app"]
format = "ULFO"
files = [app]
symlinks = {"Applications": "/Applications"}
icon_locations = {"Headless Mic.app": (170, 205), "Applications": (470, 205)}
icon = defines["src"] + "/Resources/AppIcon.icns"
background = defines["src"] + "/packaging/dmg-background.tiff"
window_rect = ((300, 300), (640, 400))
default_view = "icon-view"
icon_size = 112
text_size = 13
show_status_bar = show_tab_view = show_toolbar = show_pathbar = show_sidebar = False
