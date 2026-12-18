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
#          Copyright 2020-2026 Paul RASCLE www.openfields.fr             #
#                                                                        #
##########################################################################

# J4c-01 : smoke test CI etendu, script UNIQUE partage par les 3 scripts CI
# (ci_linux_lean.sh, ci_windows_lean.ps1, ci_macos_lean.zsh), acte DJ4c-1.
#
# Utilisation : python smoke_cloud_test.py [repertoire_travail]
#  - le repertoire de travail (defaut : tempfile.mkdtemp) recoit le nuage
#    ASCII genere et le .bin exporte ; les scripts CI passent leur dossier de
#    build pour retrouver les artefacts en cas d echec.
#  - derniere ligne de sortie : "SMOKE CLOUD OK" si succes.
#
# Etapes :
#  1. import du package cloudComPy (initCC + chargement des plugins, cf.
#     pybind11/__init__-<OS>.py.in) ; faulthandler actif (dump toutes les
#     60 s) pour diagnostiquer un gel, comme l ancien smoke Windows.
#  2. synthese autonome d un nuage ~100000 points : grille z = sin(h.r)/r a
#     la maniere de gendata.getSampleCloud, ecrite en ASCII .xyz : aucune
#     dependance externe ni fichier de donnees (DJ4c-1, DJ4-3).
#  3. cc.loadPointCloud : verification du nombre de points et de la bbox
#     attendus (tolerance 1e-4 : ASCII 6 decimales + stockage float32).
#  4. cc.computeNormals puis verification hasNormals.
#  5. cc.SavePointCloud en .bin natif, re-import, verification taille et
#     bbox identiques (tolerance 1e-5 : .bin sans perte float32).
#  6. budget vise : quelques secondes par OS.
#
# Environnement : QT_QPA_PLATFORM=offscreen pose par les scripts CI Linux et
# Windows ; macOS garde le defaut cocoa (pas de rendu demande ici).

import faulthandler
import math
import os
import sys
import tempfile

faulthandler.dump_traceback_later(60, repeat=True)

print("etape 1 : import du package cloudComPy", flush=True)
import cloudComPy as cc

# l import de cloudComPy execute deja l initialisation (initCC) et le
# chargement des plugins CloudCompare.
# l attribut _cloudComPy n existe que sur Linux/Windows (from ._cloudComPy) ;
# sur macOS le __init__ importe le module natif en absolu (from _cloudComPy)
# apres avoir ajoute le dossier .dylibs a sys.path : pas d attribut.
print("package :", cc.__file__, flush=True)
native = getattr(cc, "_cloudComPy", None)
if native is not None:
    print("module natif :", native.__file__, flush=True)
print("type scalaire :", cc.getScalarType(), flush=True)
# diagnostic des plugins natifs (informatif, sans assertion : les builds
# lean desactivent certains plugins selon l OS, ex PCL absent de CI Linux)
print("plugin PCL charge :", cc.isPluginPCL(), flush=True)

# etape 2 : synthese autonome du nuage (~100000 points, grille reguliere)
print("etape 2 : synthese du nuage ~100000 points", flush=True)
if len(sys.argv) > 1:
    workDir = sys.argv[1]
    os.makedirs(workDir, exist_ok=True)
else:
    workDir = tempfile.mkdtemp(prefix="smoke_cloud_")
print("repertoire de travail :", workDir, flush=True)

h = 5.0
n = 316                  # 316 x 316 = 99856 points
step = 10.0 / n          # grille [-5, 5) par pas regulier
xmin = ymin = -5.0        # bbox attendue : [-5, 5-step] en x et y
xmax = ymax = -5.0 + (n - 1) * step
zmin = zmax = None
xyzPath = os.path.join(workDir, "smoke_cloud.xyz")
with open(xyzPath, "w") as f:
    for i in range(n):
        x = -5.0 + i * step
        for j in range(n):
            y = -5.0 + j * step
            r = math.sqrt(x * x + y * y)
            z = math.sin(h * r) / r if r > 0.0 else h
            if zmin is None or z < zmin:
                zmin = z
            if zmax is None or z > zmax:
                zmax = z
            f.write("%f %f %f\n" % (x, y, z))
print("fichier ASCII genere :", xyzPath, flush=True)

# etape 3 : import du nuage, verification taille et bbox
print("etape 3 : import du nuage et verification bbox", flush=True)
cloud = cc.loadPointCloud(xyzPath)
npts = n * n
if cloud.size() != npts:
    raise RuntimeError("taille attendue %d, obtenue %d" % (npts, cloud.size()))

import numpy as np

arr = cloud.toNpArray()
if arr.shape != (npts, 3):
    raise RuntimeError("toNpArray : forme attendue (%d, 3), obtenue %s"
                       % (npts, arr.shape))
amin = arr.min(axis=0)
amax = arr.max(axis=0)
bbox_expected = (xmin, ymin, zmin, xmax, ymax, zmax)
bbox_cloud = tuple(amin.tolist()) + tuple(amax.tolist())
if not np.allclose(bbox_cloud, bbox_expected, atol=1e-4):
    raise RuntimeError("bbox attendue %s, obtenue %s"
                       % (bbox_expected, bbox_cloud))
print("taille et bbox OK : %d points, z dans [%.3f, %.3f]"
      % (npts, zmin, zmax), flush=True)

# etape 4 : calcul des normales
print("etape 4 : computeNormals", flush=True)
if cloud.hasNormals():
    raise RuntimeError("normales deja presentes avant le calcul")
cc.computeNormals([cloud])
if not cloud.hasNormals():
    raise RuntimeError("normales absentes apres computeNormals")
print("normales OK", flush=True)

# etape 5 : export .bin natif, re-import, verifications
print("etape 5 : export .bin puis re-import", flush=True)
binPath = os.path.join(workDir, "smoke_cloud.bin")
res = cc.SavePointCloud(cloud, binPath)
# SavePointCloud retourne un code CC_FERR_* (CC_FERR_NO_ERROR = 0 en cas de
# succes, cf. test001), PAS un nombre d entites : ne pas tester res == 0.
if res != cc.CC_FERR_NO_ERROR:
    raise RuntimeError("echec de SavePointCloud vers %s (code %s)"
                       % (binPath, res))
if not os.path.isfile(binPath):
    raise RuntimeError("fichier .bin absent : %s" % binPath)
cloud2 = cc.loadPointCloud(binPath)
if cloud2.size() != npts:
    raise RuntimeError("re-import .bin : taille attendue %d, obtenue %d"
                       % (npts, cloud2.size()))
arr2 = cloud2.toNpArray()
if arr2.shape != (npts, 3):
    raise RuntimeError("re-import .bin : forme inattendue %s" % (arr2.shape,))
bbox2 = (tuple(arr2.min(axis=0).tolist()) + tuple(arr2.max(axis=0).tolist()))
if not np.allclose(bbox2, bbox_cloud, atol=1e-5):
    raise RuntimeError("re-import .bin : bbox %s differente de %s"
                       % (bbox2, bbox_cloud))
print("export .bin et re-import OK :", binPath, flush=True)

faulthandler.cancel_dump_traceback_later()
print("SMOKE CLOUD OK", flush=True)
