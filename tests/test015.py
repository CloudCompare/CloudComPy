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
from gendata import getSampleCloud, getSampleCloud2, dataDir, isCoordEqual

cloud1 = cc.loadPointCloud(getSampleCloud2(3.0,0, 0.1))
cloud1.setName("cloud1")

mesh1 = cc.ccMesh.triangulate(cloud=cloud1, type=cc.TRIANGULATION_TYPES.DELAUNAY_2D_AXIS_ALIGNED, dim=2)
mesh1.setName("mesh1")

#---samplePoints01-begin
cloud2=mesh1.samplePoints(densityBased=True, samplingParameter=50, withNormals=True)
cloud2.setName("cloud2")
#---samplePoints01-end
# Density-based sampling: the expected count is mesh surface x density; the
# per-triangle fractional rounding is drawn at random (std::random_device),
# so the count varies slightly at each run; the ±20% margin is generous.
if not math.isclose(cloud2.size(), 6489, rel_tol=0.20):
    raise RuntimeError

cloud3=mesh1.samplePoints(True, 500, withRGB=True)
cloud3.setName("cloud3")
if not math.isclose(cloud3.size(), 64641, rel_tol=0.20):
    raise RuntimeError

cloud4=mesh1.samplePoints(False, 1000, withTexture=True)
cloud4.setName("cloud4")
# With a fixed number of points requested, the same stochastic per-triangle
# rounding distributes the count around the requested value: ±20% is generous.
if not math.isclose(cloud4.size(), 1000, rel_tol=0.20):
    raise RuntimeError

cloud5=mesh1.samplePoints(False, 100000)
cloud5.setName("cloud5")
if not math.isclose(cloud5.size(), 100000, rel_tol=0.20):
    raise RuntimeError

cc.SaveEntities([cloud1, mesh1, cloud2, cloud3, cloud4, cloud5], os.path.join(dataDir, "samplemesh.bin"))

