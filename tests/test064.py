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
import numpy as np
import requests

os.environ["_CCTRACE_"]="ON" # only if you want C++ debug traces

import cloudComPy as cc
from gendata import dataExtDir

# STEP files from the OpenFields download area (same place as the .las data of test020).
# The STEP filter ('STEP CAD file (*.step *.stp)', extensions 'step' and 'stp') is
# the only filter claiming these extensions: no explicit fileFilter argument is needed.
# Without a GUI interface, the tessellation uses the default linear deflection (1e-3).

stepFiles = ["Fuse_1.step", "screw.step", "linkrods.step"]
for name in stepFiles:
    if not os.path.isfile(os.path.join(dataExtDir, name)):
        if not os.path.exists(dataExtDir):
            os.makedirs(dataExtDir)
        url = "https://www.simulation.openfields.fr/phocadownload/" + name
        r = requests.get(url)
        if not r.content.startswith(b"ISO-10303-21"):
            raise RuntimeError("STEP download failed for %s" % name)
        with open(os.path.join(dataExtDir, name), 'wb') as f:
            f.write(r.content)

def checkStepMesh(mesh, name):
    if mesh.size() <= 0:
        raise RuntimeError("STEP import: no triangle in %s" % name)
    if not mesh.hasTriNormals():
        raise RuntimeError("STEP import: per-triangle normals expected for %s" % name)
    verts = mesh.getAssociatedCloud()
    if verts is None or verts.size() <= 0:
        raise RuntimeError("STEP import: no vertex in %s" % name)
    coords = verts.toNpArrayCopy()
    if not np.all(np.isfinite(coords)):
        raise RuntimeError("STEP import: non finite coordinates in %s" % name)
    bbMin = coords.min(axis=0)
    bbMax = coords.max(axis=0)
    if not np.any(bbMax > bbMin):
        raise RuntimeError("STEP import: degenerate bounding box for %s" % name)
    return mesh.size()

#---StepCAD01-begin
res = cc.importFile(os.path.join(dataExtDir, "Fuse_1.step"))
#---StepCAD01-end
if len(res[0]) != 1:
    # qStepCADImport plugin not available in this installation
    print("Test skipped")
    sys.exit(0)

triCounts = {}
for name in stepFiles:
    res = cc.importFile(os.path.join(dataExtDir, name))
    if len(res[0]) != 1:
        raise RuntimeError("STEP import failed for %s" % name)
    triCounts[name] = checkStepMesh(res[0][0], name)
    print("%s: %d triangles" % (name, triCounts[name]))

# the explicit fileFilter argument requires the rebuilt cloudComPy module:
# it is missing from the signature of a module installed before the change
if "fileFilter" in cc.importFile.__doc__:
    resFilter = cc.importFile(os.path.join(dataExtDir, "screw.step"),
                              fileFilter="STEP CAD file (*.step *.stp)")
    if len(resFilter[0]) != 1:
        raise RuntimeError("STEP import with explicit fileFilter failed")
    if resFilter[0][0].size() != triCounts["screw.step"]:
        raise RuntimeError("STEP import: unexpected triangle count with explicit fileFilter")
else:
    print("cloudComPy without fileFilter argument: explicit filter selection not tested")

print("test064 done")
