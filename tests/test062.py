#!/usr/bin/env python3

##########################################################################
#                                                                        #
#                              CloudComPy                                #
#                                                                        #
#  This program is free software; you can redistribute it and/or modify  #
#  it under the terms of the GNU General Public License as published by  #
#  the Free Software Foundation; either version 3 of the License, or     #
#  any later version.                                                    #
#                                                                        #
#  This program is distributed in the hope that it will be useful,       #
#  but WITHOUT ANY WARRANTY; without even the implied warranty of        #
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the          #
#  GNU General Public License for more details.                          #
#                                                                        #
#  You should have received a copy of the GNU General Public License     #
#  along with this program. If not, see <https://www.gnu.org/licenses/>. #
#                                                                        #
#          Copyright 2020-2025 Paul RASCLE www.openfields.fr             #
#                                                                        #
##########################################################################

import os
import sys
import math

os.environ["_CCTRACE_"]="ON" # only if you want C++ debug traces

import cloudComPy as cc
from gendata import getCSVMatrix, dataDir

# The 'csv' extension is claimed by both the ASCII filter (priority 2)
# and the CSV matrix filter (default priority 25).
# Without an explicit filter, the ASCII filter always wins the selection:
# the CSV matrix filter is only reachable through the fileFilter argument
# of importFile (exact filter name).

#---CSVMatrix01-begin
res = cc.importFile(getCSVMatrix("matrix1", 4, 5),
                    mode=cc.CC_SHIFT_MODE.AUTO,
                    fileFilter="CSV matrix cloud (*.csv)")
#---CSVMatrix01-end

if len(res[1]) != 1:
    # qCSVMatrixIO plugin not available in this installation
    print("Test skipped")
    sys.exit(0)

cloud = res[1][0]
if cloud.size() != 20:
    raise RuntimeError("CSV matrix: expected 20 points, got %d" % cloud.size())

# Without a GUI interface, the CSV matrix filter uses its default parameters:
# separator ',', x and y spacing 1, rows not inverted, loaded as a cloud.
# Point (i, j) of the matrix is at (i, j) with z = j + 0.1*i
coords = cloud.toNpArrayCopy()
nrows = 4
ncols = 5
for j in range(nrows):
    for i in range(ncols):
        p = coords[j*ncols+i]
        if (not math.isclose(float(p[0]), i, abs_tol=1.e-5)
                or not math.isclose(float(p[1]), j, abs_tol=1.e-5)
                or not math.isclose(float(p[2]), j + 0.1*i, abs_tol=1.e-5)):
            raise RuntimeError("CSV matrix: unexpected coordinates at (i=%d, j=%d): %s"
                               % (i, j, str(p)))

print("test062 done")
