# vmax.py "chuoi tieu de": phong to cua so co tieu de chua chuoi (python2 + gtk, trong may ao)
import gtk.gdk, subprocess, sys
key = sys.argv[1]
out = subprocess.Popen(["xwininfo", "-root", "-tree"], stdout=subprocess.PIPE).communicate()[0]
for line in out.splitlines():
    if key in line and '"' in line:
        wid = int(line.split()[0], 16)
        w = gtk.gdk.window_foreign_new(wid)
        if w and w.get_geometry()[2] > 300:
            w.maximize(); gtk.gdk.flush(); print "max", hex(wid), w.get_geometry()
