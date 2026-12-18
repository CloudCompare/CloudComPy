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
import psutil

os.environ["_CCTRACE_"]="ON" # only if you want C++ debug traces

import cloudComPy as cc
from gendata import dataDir, getSampleCloud

#---extractCC01-begin
process = psutil.Process(os.getpid())
mem_start = process.memory_full_info().uss
cloud = cc.loadPointCloud(getSampleCloud(5.0))
bbox = cc.ccBBox((-5.0, -5.0, 0.), (5., 5., 1.), True)
res=cc.ExtractSlicesAndContours(entities=[cloud], bbox=bbox)
clouds = res[0]
print('input data memory usage:', process.memory_full_info().uss - mem_start)
#---extractCC01-end

# Memory metric for this test: "uss" (unique set size), the memory private
# to this process, preferred to "rss" (resident set size): after a sleep on
# macOS, memory compression changes the number of resident pages without any
# change in the allocations, which produced intermittent false leak alarms
# with "rss". "uss" is available on Linux, macOS and Windows with the psutil
# version pinned in the CloudComPy environments (7.x). Note: psutil 8 will
# deprecate memory_full_info() in favor of memory_footprint(), with the same
# "uss" field.

if cc.getScalarType() == 'float32':
    sizePoint = 4
else:
    sizePoint = 8

#---extractCC02-begin
for i in range(10):
    mem_start = process.memory_full_info().uss
    res2 = cc.ExtractConnectedComponents(clouds=clouds, octreeLevel=6, randomColors=True)
    components = res2[1]
    for comp in components:
        comp.showColors(True)
    #---extractCC02-end
    if res2[0] != 1: # the number of clouds in input
        raise RuntimeError
    if len(components) != 12:
        raise RuntimeError
    if i == 0:
        # analytic nominal size of the components: coordinates (3 x sizePoint)
        # plus one color per point (4 bytes, randomColors=True). It is the
        # reference of the leak check at the end of this test: an analytic
        # size is immune to the measurement noise that made the previous
        # measured-delta comparison fail intermittently after a sleep on macOS.
        nominalMem = sum(comp.size() for comp in components) * (3 * sizePoint + 4)
    #---extractCC03-begin
    for comp in components:
        cc.deleteEntity(comp)
    # be sure to have no more Python variable referencing the deleted items
    components = None
    res2 = None
    addedMemory = process.memory_full_info().uss - mem_start
    print(f'iteration {i}, ExtractConnectedComponents added memory: ', addedMemory)
    #---extractCC03-end
    curMem = mem_start + addedMemory
    print(f"MEMLOG test=042 iter={i} cur={curMem} added={addedMemory} nominal={nominalMem}")
    if i < 2:
        # Warm-up of the leak check: the two first iterations absorb the
        # one-off effects (allocator arenas, pages becoming resident, and
        # the memory decompression that may follow a sleep on macOS).
        # Taking the reference on iteration 0 was the cause of intermittent
        # false failures: the reference is taken only once settled.
        refMem = curMem
        maxMem = curMem
    elif curMem > maxMem:
        maxMem = curMem

# Leak check: the threshold is a multiple of the ANALYTIC nominal size of the
# components, not of a measured delta: a real leak adds of the order of
# nominalMem at each iteration and exceeds the threshold within a few
# iterations, while the measurement noise of "uss" stays far below it.
threshold = 2.0 * nominalMem
print(f"MEMLOG test=042 ref={refMem} max={maxMem} nominal={nominalMem} threshold={threshold}")
if maxMem - refMem > threshold:
    raise RuntimeError
