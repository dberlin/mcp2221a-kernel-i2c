# mcp2221a-kernel-i2c

An out-of-tree build of the mainline Linux `hid-mcp2221` driver with one
change: the I2C bus clock frequency is exposed as a module parameter and its
default is lowered from 400 kHz to **100 kHz**.

## Install

The module is built and installed under the **upstream module name**
(`hid_mcp2221`) on purpose. On Fedora/RHEL, DKMS installs to
`/lib/modules/<kernel>/extra/`; depmod's search order ranks both `extra/`
and `updates/` above the in-tree `kernel/` directory, so once this module is
DKMS-installed it transparently overrides the stock driver — no blacklisting
or renaming required. (This also means: only build/install this on a kernel
where you're prepared to run the patched driver — it isn't a separate
coexisting module.)

### DKMS (recommended — auto-rebuilds on kernel upgrades)

    sudo mkdir -p /usr/src/hid-mcp2221-1.0
    sudo cp hid-mcp2221.c hid-ids.h Makefile dkms.conf /usr/src/hid-mcp2221-1.0/
    sudo dkms add     hid-mcp2221/1.0
    sudo dkms build   hid-mcp2221/1.0
    sudo dkms install hid-mcp2221/1.0

Verify the override took effect:

    modprobe --show-depends hid_mcp2221
    # should resolve to .../extra/hid-mcp2221.ko(.xz), not kernel/drivers/hid/

To reload it immediately instead of waiting for the next boot/hotplug:

    sudo rmmod hid_mcp2221
    sudo modprobe hid_mcp2221

Undo (restore the stock driver):

    sudo dkms remove hid-mcp2221/1.0 --all

### Persistent speed setting

The compiled-in default is already 100 kHz, but to make the setting explicit
and self-documenting (or to pick a different rate for your hardware):

    sudo cp hid-mcp2221.conf /etc/modprobe.d/hid-mcp2221.conf

`hid-mcp2221.conf` contains:

    options hid_mcp2221 i2c_clk_freq=100

One-off override without the file:

    sudo modprobe hid_mcp2221 i2c_clk_freq=50

### Building without DKMS (dev loop)

    make                # builds hid-mcp2221.ko against the running kernel
    make load            # unloads the in-tree driver and inserts this build
    make unload           # restores the stock in-tree driver

`KDIR` can be overridden to build against a different kernel tree:

    make KDIR=/lib/modules/<kernel>/build

## Why not just extract the kernel source and patch it in place?

You can — this repo exists for people who'd rather not track down and patch
their distro's kernel source package just to change one constant. The kernel
source used as the base here was obtained via:

    dnf download --source kernel-$(uname -r | sed 's/\.x86_64$//')
    rpm2cpio kernel-*.src.rpm | cpio -idmv
    tar -xf linux-*.tar.xz --strip-components=3 \
        linux-*/drivers/hid/hid-mcp2221.c linux-*/drivers/hid/hid-ids.h

(`hid-ids.h` is a private header not shipped in `kernel-devel`/`kernel-headers`,
so it has to come from the full kernel source tree.)

## License

`hid-mcp2221.c` and `hid-ids.h` are copyright their original authors and
licensed GPL-2.0-only, per the SPDX header in the file (originally: Rishi
Gupta, from mainline Linux `drivers/hid/hid-mcp2221.c`). The change in this
repo is offered under the same license.
