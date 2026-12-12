#!/bin/bash

(
    top=$(gettop) && [ -n "$top" ] || exit 1
    samsung="$top/hardware/samsung"
    gadget="$samsung/aidl/usb/gadget/UsbGadget.cpp"
    patch="$top/device/samsung/s5e8825-common/patches/hardware_samsung/0001-aidl-usb-gadget-Link-mass-storage-when-media-is-loaded.patch"

    if [ ! -f "$gadget" ]; then
        exit 0
    fi

    if grep -Fq 'ReadFileToString(FUNCTIONS_PATH "mass_storage.0/lun.0/file", &backingFile)' "$gadget" &&
        grep -Fq '!Trim(backingFile).empty()' "$gadget" &&
        grep -Fq 'if (linkFunction("mass_storage.0", i) == 0)' "$gadget"; then
        exit 0
    fi

    if ! git -C "$samsung" apply "$patch"; then
        printf 's5e8825-common: Failed to apply %s\n' "${patch##*/}" >&2
        exit 1
    fi
)
