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
#include <string.h>
#include "pm3.h"
#include "cmdhw.h"
#include "proxmark3.h"

int main(int argc, char **argv) {
    const char *port = NULL;
    const char *command = NULL;
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--version") == 0) {
            pm3_init();
            pm3_version(true, true);
            return 0;
        }
        if (strcmp(argv[i], "-p") == 0 && i + 1 < argc) {
            port = argv[++i];
        } else if (strcmp(argv[i], "-c") == 0 && i + 1 < argc) {
            command = argv[++i];
        }
    }
    if (port == NULL || command == NULL) {
        return 2;
    }
    pm3 *dev = pm3_open(port);
    int result = pm3_console(dev, command, false, false);
    pm3_close(dev);
    return result;
}
