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
import numpy as np

os.environ["_CCTRACE_"]="ON" # only if you want C++ debug traces

import cloudComPy as cc
from gendata import getSampleCloud, getSampleCloud2, getSamplePoly2, dataDir, isCoordEqual

# This test exercises API methods not covered by the other tests.

# --- ScalarField: elementary methods (add, swap, invalid value, resize...)

sf = cc.ccScalarField("sfTest")
if not sf.isSerializable():
    raise RuntimeError
n = 5
sf.resizeSafe(n, False, 0.)
sf.fromNpArrayCopyFloat(np.arange(n, dtype=np.float32), 0.)
if sf.currentSize() != n:
    raise RuntimeError
for i in range(n):
    if not math.isclose(sf.getValue(i), i, abs_tol=1.e-6):
        raise RuntimeError("ScalarField: unexpected value %s at index %d"
                           % (str(sf.getValue(i)), i))
sf.addElement(3.25)
if sf.currentSize() != n + 1:
    raise RuntimeError
sf.swap(0, n)
if not math.isclose(sf.getValue(0), 3.25, abs_tol=1.e-6):
    raise RuntimeError
if not math.isclose(sf.getValue(n), 0., abs_tol=1.e-6):
    raise RuntimeError
sf.flagValueAsInvalid(0)
if not math.isnan(sf.getValue(0)):
    raise RuntimeError
sf.computeMinAndMax()
sf.reserveSafe(2 * n)
sf.setName("sfRenamed")
if sf.getName() != "sfRenamed":
    raise RuntimeError

# --- ccPointCloud: scalar fields management (add, select, delete)

cloud = cc.loadPointCloud(getSampleCloud(5.0))

if not cloud.exportCoordToSF(False, False, True):
    raise RuntimeError
sfDic = cloud.getScalarFieldDic()
if "Coord. Z" not in sfDic:
    raise RuntimeError

idx = cloud.addScalarField("sfAdded")
if idx < 0:
    raise RuntimeError
cloud.setCurrentDisplayedScalarField(idx)
if cloud.getCurrentDisplayedScalarFieldIndex() != idx:
    raise RuntimeError
sfDisplayed = cloud.getCurrentDisplayedScalarField()
if sfDisplayed is None:
    raise RuntimeError
if sfDisplayed.getName() != "sfAdded":
    raise RuntimeError

cloud.deleteScalarField(idx)
sfDic = cloud.getScalarFieldDic()
if "sfAdded" in sfDic:
    raise RuntimeError
if cloud.getCurrentDisplayedScalarFieldIndex() == idx:
    raise RuntimeError

cloud.deleteAllScalarFields()
if cloud.hasScalarFields():
    raise RuntimeError
if cloud.getCurrentDisplayedScalarFieldIndex() != -1:
    raise RuntimeError

# --- primitives: setters and getters not covered elsewhere

def dist3(p1, p2):
    return math.sqrt(sum((a - b)**2 for a, b in zip(p1, p2)))

sphere = cc.ccSphere(1.5)
if not math.isclose(sphere.getRadius(), 1.5, abs_tol=1.e-6):
    raise RuntimeError
sphere.setRadius(2.5)
if not math.isclose(sphere.getRadius(), 2.5, abs_tol=1.e-6):
    raise RuntimeError

cone = cc.ccCone(3., 1., 2.)
if not math.isclose(cone.getHeight(), 2., abs_tol=1.e-6):
    raise RuntimeError
if not math.isclose(cone.getBottomRadius(), 3., abs_tol=1.e-6):
    raise RuntimeError
if not math.isclose(cone.getTopRadius(), 1., abs_tol=1.e-6):
    raise RuntimeError
if not math.isclose(cone.getSmallRadius(), 1., abs_tol=1.e-6):
    raise RuntimeError
if not math.isclose(cone.getLargeRadius(), 3., abs_tol=1.e-6):
    raise RuntimeError
if not math.isclose(dist3(cone.getBottomCenter(), cone.getTopCenter()),
                   cone.getHeight(), abs_tol=1.e-4):
    raise RuntimeError
if not math.isclose(dist3(cone.getSmallCenter(), cone.getLargeCenter()),
                    cone.getHeight(), abs_tol=1.e-4):
    raise RuntimeError
cone.setHeight(4.)
if not math.isclose(cone.getHeight(), 4., abs_tol=1.e-6):
    raise RuntimeError
cone.setBottomRadius(2.5)
if not math.isclose(cone.getBottomRadius(), 2.5, abs_tol=1.e-6):
    raise RuntimeError
cone.setTopRadius(1.5)
if not math.isclose(cone.getTopRadius(), 1.5, abs_tol=1.e-6):
    raise RuntimeError

cylinder = cc.ccCylinder(0.5, 6.0)
cylinder.setRadius(1.5)
if not math.isclose(cylinder.getBottomRadius(), 1.5, abs_tol=1.e-6):
    raise RuntimeError

plane = cc.ccPlane(3.0, 4.0)
plane.setXWidth(5.0, True)
plane.setYWidth(6.0, True)
verts = plane.getAssociatedCloud().toNpArrayCopy()
if verts.shape != (4, 3):
    raise RuntimeError
if not math.isclose(float(verts[:, 0].max() - verts[:, 0].min()), 5.0, abs_tol=1.e-5):
    raise RuntimeError
if not math.isclose(float(verts[:, 1].max() - verts[:, 1].min()), 6.0, abs_tol=1.e-5):
    raise RuntimeError

box = cc.ccBox((1., 2., 3.))
if not isCoordEqual(box.getDimensions(), (1., 2., 3.), tol=1.e-6):
    raise RuntimeError
box.setDimensions((4., 5., 6.))
if not isCoordEqual(box.getDimensions(), (4., 5., 6.), tol=1.e-6):
    raise RuntimeError
verts = box.getAssociatedCloud().toNpArrayCopy()
if not math.isclose(float(verts[:, 0].max() - verts[:, 0].min()), 4.0, abs_tol=1.e-5):
    raise RuntimeError
if not math.isclose(float(verts[:, 1].max() - verts[:, 1].min()), 5.0, abs_tol=1.e-5):
    raise RuntimeError
if not math.isclose(float(verts[:, 2].max() - verts[:, 2].min()), 6.0, abs_tol=1.e-5):
    raise RuntimeError

# --- ccSensor

sensor = cc.ccSensor("aSensor")
if sensor.getType() != cc.CC_SENSOR_TYPE.UNKNOWN_SENSOR:
    raise RuntimeError
sensor.setGraphicScale(2.5)
if not math.isclose(sensor.getGraphicScale(), 2.5, abs_tol=1.e-6):
    raise RuntimeError
mat = cc.ccGLMatrix()
mat.initFromParameters(0.5, (0., 1., 0.), (5., 6., 3.))
sensor.setRigidTransformation(mat)
if sensor.getRigidTransformation().toString() != mat.toString():
    raise RuntimeError
if not sensor.addPosition(mat):
    raise RuntimeError

# --- Cloud2CloudDistancesComputationParams: split distances

params = cc.Cloud2CloudDistancesComputationParams()
if not params.setSplitDistances(10):
    raise RuntimeError
for i in range(3):
    sfSplit = params.getSplitDistance(i)
    if sfSplit is None:
        raise RuntimeError
    if sfSplit.currentSize() != 10:
        raise RuntimeError
if params.getSplitDistance(3) is not None:
    raise RuntimeError

# --- ccFacet: RMS, normal inversion, origin points, setters, clone

cloudF = cc.loadPointCloud(getSampleCloud(5.0))
poly = cc.loadPolyline(getSamplePoly2("poly2"))
poly.setClosed(True)
cloudCropZ = cloudF.crop2D(poly, 2, True)

facet = cc.ccFacet.Create(cloudCropZ)
rms = facet.getRMS()
if not math.isfinite(rms) or rms < 0:
    raise RuntimeError
normal1 = facet.getNormal()
if len(normal1) != 3:
    raise RuntimeError
facet.invertNormal()
normal2 = facet.getNormal()
if not all(math.isclose(a, -b, abs_tol=1.e-6) for a, b in zip(normal2, normal1)):
    raise RuntimeError

origin = facet.getOriginPoints()
if origin is not None:
    if origin.size() != cloudCropZ.size():
        raise RuntimeError
facet.setOriginPoints(cloudCropZ)
if facet.getOriginPoints() is None:
    raise RuntimeError
if facet.getOriginPoints().size() != cloudCropZ.size():
    raise RuntimeError

poly2d = cc.ccPolyline([(0., 0.), (0., 1.), (1., 1.), (1., 0.)], True)
facet.setContour(poly2d)
contour = facet.getContour()
if contour is None or contour.size() != 4:
    raise RuntimeError

facet.setContourVertices(cloudCropZ)
vertC = facet.getContourVertices()
if vertC is None or vertC.size() != cloudCropZ.size():
    raise RuntimeError

mesh = cc.ccMesh.triangulate(cloudCropZ, cc.TRIANGULATION_TYPES.DELAUNAY_2D_AXIS_ALIGNED, dim=2)
facet.setPolygon(mesh)
polygon = facet.getPolygon()
if polygon is None or polygon.size() != mesh.size():
    raise RuntimeError

facetClone = facet.clone()
if not math.isclose(facetClone.getSurface(), facet.getSurface(), rel_tol=1.e-6):
    raise RuntimeError
eq1 = facet.getPlaneEquation()
eq2 = facetClone.getPlaneEquation()
if not all(math.isclose(a, b, abs_tol=1.e-6) for a, b in zip(eq1, eq2)):
    raise RuntimeError

# --- RANSAC_SD plugin: primitive selection parameters

if cc.isPluginRANSAC_SD():
    import cloudComPy.RANSAC_SD
    ransacParams = cc.RANSAC_SD.RansacParams()
    RPT = cc.RANSAC_SD.RANSAC_PRIMITIVE_TYPES
    # default: plane, sphere and cylinder enabled; cone and torus disabled
    if not ransacParams.getPrimEnabled(RPT.RPT_PLANE):
        raise RuntimeError
    if not ransacParams.getPrimEnabled(RPT.RPT_SPHERE):
        raise RuntimeError
    if not ransacParams.getPrimEnabled(RPT.RPT_CYLINDER):
        raise RuntimeError
    if ransacParams.getPrimEnabled(RPT.RPT_CONE):
        raise RuntimeError
    if ransacParams.getPrimEnabled(RPT.RPT_TORUS):
        raise RuntimeError
    ransacParams.setPrimEnabled(RPT.RPT_CONE, True)
    if not ransacParams.getPrimEnabled(RPT.RPT_CONE):
        raise RuntimeError
    ransacParams.setPrimEnabled(RPT.RPT_PLANE, False)
    if ransacParams.getPrimEnabled(RPT.RPT_PLANE):
        raise RuntimeError
    ransacParams.optimizeForCloud(cloudF)

# --- PCL plugin: FastGlobalRegistrationFilter auto radius

if cc.isPluginPCL():
    import cloudComPy.PCL
    cloudA = cc.loadPointCloud(getSampleCloud2(3.0, 0, 0.1))
    cloudB = cc.loadPointCloud(getSampleCloud2(3.0, 1.5, 0.1))
    fgr = cc.PCL.FastGlobalRegistrationFilter()
    fgr.setParameters(cloudA, [cloudB], 0.) # null radius: auto radius computed per cloud
    if fgr.getAutoRadius() <= 0:
        raise RuntimeError

print("test063 done")
