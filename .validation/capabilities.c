//-----------------------------------------------------------------------------
// Copyright (C) Proxmark3 contributors. See AUTHORS.md for details.
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// See LICENSE.txt for the text of the license.
//-----------------------------------------------------------------------------
#include <stdio.h>
#include "pm3_cmd.h"

int main(void) {
    const capabilities_t caps = {
        .version = CAPABILITIES_VERSION,
        .bigbuf_size = 40000,
        .via_usb = true,
        .compiled_with_lf = true,
        .compiled_with_hitag = true,
        .compiled_with_em4x50 = true,
        .compiled_with_em4x70 = true,
        .compiled_with_zx8211 = true,
        .compiled_with_hfsniff = true,
        .compiled_with_hfplot = true,
        .compiled_with_iso14443a = true,
        .compiled_with_iso14443b = true,
        .compiled_with_iso15693 = true,
        .compiled_with_felica = true,
        .compiled_with_legicrf = true,
        .compiled_with_iclass = true,
        .compiled_with_seos = true,
        .compiled_with_nfcbarcode = true,
        .max_cmd_data_size = 512,
        .em_size = 4096,
    };
    return fwrite(&caps, sizeof(caps), 1, stdout) == 1 ? 0 : 1;
}
