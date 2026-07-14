# Out-of-tree build of a patched hid-mcp2221 (I2C clock default 100 kHz).
#
# The module keeps the upstream name (hid_mcp2221) on purpose: installed to
# the DKMS location (/extra on Fedora), depmod's search order ranks it above
# the in-tree kernel/ copy, so this build transparently overrides the stock
# driver. See dkms.conf.
obj-m += hid-mcp2221.o

KDIR ?= /lib/modules/$(shell uname -r)/build
PWD  := $(shell pwd)

all:
	$(MAKE) -C $(KDIR) M=$(PWD) modules

clean:
	$(MAKE) -C $(KDIR) M=$(PWD) clean

# --- dev convenience (out-of-tree, without DKMS) ---
# Swap the running in-tree driver for this freshly built one.
load: all
	-sudo modprobe industrialio
	-sudo modprobe -r hid_mcp2221
	sudo insmod ./hid-mcp2221.ko

# Drop ours and restore the stock in-tree module.
unload:
	-sudo rmmod hid_mcp2221
	sudo modprobe hid_mcp2221
