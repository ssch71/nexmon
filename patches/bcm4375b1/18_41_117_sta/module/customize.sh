# Copyright (c) 2026 ssch71
# SPDX-License-Identifier: GPL-3.0-or-later
SKIPUNZIP=0

STOCK=/vendor/firmware/bcmdhd_sta.bin_b1
# md5 of the stock 18.41.117 STA firmware this patch was built against
EXPECT_MD5=2a24f3b7378ff297ce0eae2eb047f4d0

ui_print "- nexmon S20 (BCM4375B1 18.41.117)"

if [ ! -f "$STOCK" ]; then
    ui_print "! $STOCK not found on this device"
    abort   "! This module is for the BCM4375B1 S20 only"
fi

SUM=$(md5sum "$STOCK" | awk '{print $1}')
if [ "$SUM" != "$EXPECT_MD5" ]; then
    ui_print "! Stock firmware md5 $SUM"
    ui_print "! expected      $EXPECT_MD5"
    ui_print "! Your Wi-Fi firmware is a different build; the patch addresses"
    ui_print "! would not match. Not installing to avoid breaking Wi-Fi."
    abort   "! Aborting"
fi

# Keep a one-time backup of the stock firmware outside the module so it
# survives a module update; restore it by flashing it back or removing this
# module (the overlay disappears and the real /vendor file is used again).
BK=/data/adb/nexmon_s20_stock_bcmdhd_sta.bin_b1
if [ ! -f "$BK" ]; then
    cp "$STOCK" "$BK" && ui_print "- Backed up stock firmware to $BK"
fi

if [ ! -s "$MODPATH/system/vendor/firmware/bcmdhd_sta.bin_b1" ]; then
    ui_print "! Patched firmware missing from the zip"
    abort   "! Build artifact incomplete"
fi

set_perm "$MODPATH/system/vendor/firmware/bcmdhd_sta.bin_b1" 0 0 0644 u:object_r:vendor_file:s0
set_perm "$MODPATH/system/bin/nexutil" 0 2000 0755 u:object_r:system_file:s0

ui_print "- Patched firmware will overlay $STOCK"
ui_print "- nexutil installed to /system/bin/nexutil"
ui_print "- Reboot, then: svc wifi disable; su -c 'nexutil -s0x613 -i -v2'"
ui_print "- Keep a stock backup. Wrong firmware can stop Wi-Fi (recoverable"
ui_print "  by removing this module)."
