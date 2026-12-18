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
#include <vector>

#include <ccPointCloud.h>
#include <ccHObject.h>
#include <ccHObjectCaster.h>
#include "pyccTrace.h"
#include "M3C2_DocStrings.hpp"

#include "qM3C2Process.h"
#include "qM3C2Tools.h"
#include "qM3C2Dialog.h"

void initTrace_M3C2()
{
#ifdef _PYTHONAPI_DEBUG_
    ccLogTrace::settrace();
#endif
}

ccPointCloud* computeM3C2(std::vector<ccHObject*> clouds,
                          const QString& paramFilename,
                          std::vector<ccScalarField*> precisionMaps = {},
                          std::vector<double> scales = {})
{
    CCTRACE("computeM3C2");
    if (clouds.size() < 2)
    {
        CCTRACE("minimum two clouds required for M3C2 computation");
        return nullptr;
    }
    ccPointCloud* cloud1 = ccHObjectCaster::ToPointCloud(clouds[0]);
    ccPointCloud* cloud2 = ccHObjectCaster::ToPointCloud(clouds[1]);
    ccPointCloud* corePointsCloud = (clouds.size() > 2 ? ccHObjectCaster::ToPointCloud(clouds[2]) : nullptr);

    qM3C2Dialog dlg(cloud1, cloud2, nullptr, corePointsCloud);
    if (!dlg.loadParamsFromFile(paramFilename))
    {
        return nullptr;
    }

    if ((precisionMaps.size() == 6) && (scales.size() == 2))
    {
        CCTRACE("computeM3C2 using precision maps");
        // upstream moved the M3C2 params into qM3C2Process.cpp: the precision maps
        // are now set through the dialog widgets, read back by qM3C2Process::Compute
        dlg.precisionMapsGroupBox->setChecked(true);
        // the combo boxes list the scalar fields of each cloud, in cloud order
        dlg.c1SxComboBox->setCurrentIndex(cloud1->getScalarFieldIndexByName(precisionMaps[0]->getName()));
        dlg.c1SyComboBox->setCurrentIndex(cloud1->getScalarFieldIndexByName(precisionMaps[1]->getName()));
        dlg.c1SzComboBox->setCurrentIndex(cloud1->getScalarFieldIndexByName(precisionMaps[2]->getName()));
        dlg.c2SxComboBox->setCurrentIndex(cloud2->getScalarFieldIndexByName(precisionMaps[3]->getName()));
        dlg.c2SyComboBox->setCurrentIndex(cloud2->getScalarFieldIndexByName(precisionMaps[4]->getName()));
        dlg.c2SzComboBox->setCurrentIndex(cloud2->getScalarFieldIndexByName(precisionMaps[5]->getName()));
        dlg.pm1ScaleDoubleSpinBox->setValue(scales[0]);
        dlg.pm2ScaleDoubleSpinBox->setValue(scales[1]);
    }
    else
    {
        CCTRACE("computeM3C2 without precision maps");
    }
    QString errorMessage;
    ccPointCloud* outputCloud = nullptr; //only necessary for the command line version in fact
    if (!qM3C2Process::Compute(dlg, errorMessage, outputCloud, false))
    {
        CCTRACE(errorMessage.toStdString());
        return nullptr;
    }
    return outputCloud;
}

bool M3C2guessParamsToFile(std::vector<ccHObject*> clouds, const QString& paramFilename, bool fastMode)
{
    CCTRACE("M3C2guessParamsToFile");
    if (clouds.size() < 2)
    {
        CCTRACE("minimum two clouds required for M3C2 computation");
        return false;
    }
    ccPointCloud* cloud1 = ccHObjectCaster::ToPointCloud(clouds[0]);
    ccPointCloud* cloud2 = ccHObjectCaster::ToPointCloud(clouds[1]);
    ccPointCloud* corePointsCloud = (clouds.size() > 2 ? ccHObjectCaster::ToPointCloud(clouds[2]) : nullptr);

    qM3C2Dialog dlg(cloud1, cloud2, nullptr, corePointsCloud);

    dlg.guessParams(fastMode);
    dlg.saveParamsToGivenFile(paramFilename);

    return true;
}

PYBIND11_MODULE(_M3C2, m1)
{
    m1.doc() = M3C2_doc;

    m1.def("computeM3C2", computeM3C2,
           py::arg("clouds"), py::arg("paramFilename"),
           py::arg("precisionMaps")=std::vector<ccScalarField*>{}, py::arg("scales")=std::vector<double>{},
           py::return_value_policy::reference, M3C2_computeM3C2_doc);
    m1.def("initTrace_M3C2", initTrace_M3C2, M3C2_initTrace_M3C2_doc);
    m1.def("M3C2guessParamsToFile", M3C2guessParamsToFile, M3C2_M3C2guessParamsToFile_doc);
}
