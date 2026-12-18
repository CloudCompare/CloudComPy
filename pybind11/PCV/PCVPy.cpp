//##########################################################################
//#                                                                        #
//#                              CloudComPy                                #
//#                                                                        #
//#  This program is free software; you can redistribute it and/or modify  #
//#  it under the terms of the GNU General Public License as published by  #
//#  the Free Software Foundation; either version 3 of the License, or     #
//#  any later version.                                                    #
//#                                                                        #
//#  This program is distributed in the hope that it will be useful,       #
//#  but WITHOUT ANY WARRANTY; without even the implied warranty of        #
//#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the          #
//#  GNU General Public License for more details.                          #
//#                                                                        #
//#  You should have received a copy of the GNU General Public License     #
//#  along with this program. If not, see <https://www.gnu.org/licenses/>. #
//#                                                                        #
//#          Copyright 2020-2025 Paul RASCLE www.openfields.fr             #
//#                                                                        #
//##########################################################################

#include "cloudComPy.hpp"

#include <QString>
#include <stdexcept>
#include <vector>

#include <ccPointCloud.h>
#include <ccMesh.h>
#include <ccHObject.h>
#include <ccHObjectCaster.h>

#include <PCV.h>
#include <PCVCommand.h>

#include "pyccTrace.h"
#include "PCV_DocStrings.hpp"

void initTrace_PCV()
{
#ifdef _PYTHONAPI_DEBUG_
    ccLogTrace::settrace();
#endif
}

bool computeShadeVIS(std::vector<ccHObject*> clouds,
                        ccPointCloud* cloudWithNormals = nullptr,
                        int rayCount = 256,
                        int resolution = 1024,
                        bool is360 = false,
                        bool isClosedMesh = false)
{
    CCTRACE("computeShadeVIS");
    std::vector<CCVector3d> rays;
    if (cloudWithNormals)
    {
        if (cloudWithNormals->hasNormals())
        {
            unsigned count = cloudWithNormals->size();
            try
            {
                rays.resize(count);
            }
            catch (const std::bad_alloc&)
            {
                throw std::runtime_error("computeShadeVIS: not enough memory to generate the set of rays");
            }
            for (unsigned i = 0; i < count; ++i)
            {
                rays[i] = CCVector3d(cloudWithNormals->getPointNormal(i));
            }
        }
        else
        {
            throw std::runtime_error("computeShadeVIS: cloudWithNormals should have normals!");
        }
    }
    else
    {
        CCTRACE("cloudWithNormals not provided, compute sample rays on a sphere");
        if (!PCV::GenerateRays(rayCount, rays, is360))
        {
            throw std::runtime_error("computeShadeVIS: failed to generate the set of rays");
        }
    }
    if (rays.empty())
    {
        throw std::runtime_error("computeShadeVIS: no ray was generated");
    }

    ccHObject::Container candidates;
    bool hasMeshes = false;
    for (ccHObject* obj : clouds)
    {
        if (obj->isA(CC_TYPES::POINT_CLOUD))
        {
            //we need a real point cloud
            candidates.push_back(obj);
        }
        else if (obj->isKindOf(CC_TYPES::MESH))
        {
            ccGenericMesh* mesh = ccHObjectCaster::ToGenericMesh(obj);
            if (mesh->getAssociatedCloud() && mesh->getAssociatedCloud()->isA(CC_TYPES::POINT_CLOUD))
            {
                //we need a mesh with a real point cloud
                candidates.push_back(obj);
                hasMeshes = true;
            }
        }
    }

    if (!PCVCommand::Process(candidates, rays, isClosedMesh, resolution))
    {
        throw std::runtime_error("computeShadeVIS: PCVCommand::Process failed "
                                 "(see the console log; in headless environments this can be "
                                 "caused by the failure to create an OpenGL context)");
    }
    return true;
}

PYBIND11_MODULE(_PCV, m2)
{
    m2.doc() = PCV_doc;

    m2.def("computeShadeVIS", computeShadeVIS,
        py::arg("clouds"), py::arg("cloudWithNormals")=nullptr, py::arg("rayCount")=256, py::arg("resolution")=1024,
        py::arg("is360")=false, py::arg("isClosedMesh")=false, PCV_computeShadeVIS_doc);
    m2.def("initTrace_PCV", initTrace_PCV, PCV_initTrace_PCV_doc);
}
