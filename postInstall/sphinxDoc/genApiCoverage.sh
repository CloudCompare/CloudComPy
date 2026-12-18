#!/bin/sh
# genApiCoverage.sh - regenerate postInstall/sphinxDoc/apiCoverage.rst
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 3 of the License, or
# any later version.
#
#          Copyright 2020-2025 Paul RASCLE www.openfields.fr
#
# Regenerate the API test coverage table (apiCoverage.rst) from the pybind11
# sources and the test scripts. Run from anywhere:
#     sh postInstall/sphinxDoc/genApiCoverage.sh
# The awk program is passed as an argument (not loaded with 'awk -f') and the
# records are semicolon separated, for portability across restricted awk
# implementations.

set -eu

cd "$(dirname "$0")/../.."

LC_ALL=C
export LC_ALL

PROG=$(cat postInstall/sphinxDoc/apiCoverage.awk)

MODE=parse awk "$PROG" pybind11/*.cpp pybind11/*/*.cpp tests/test0*.py \
    | sort -t';' -k1,1 -k2,2 -k3,3 -k4,4 -k5,5 \
    | MODE=gen awk "$PROG" > postInstall/sphinxDoc/apiCoverage.rst

echo "postInstall/sphinxDoc/apiCoverage.rst regenerated."
