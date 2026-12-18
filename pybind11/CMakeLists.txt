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

message(STATUS "Python3 and pybind11 processing")

# --- Guard G1 (audit J2a, section 8.1):
# APPLE + BUILD_PYPI + INSTALL_PREREQUISITE_LIBRARIES ON duplicates conda
# libraries into the wheel bundle (OMP Error #15 class, J1b lesson):
# refuse this combination explicitly.
if ( APPLE AND BUILD_PYPI )
    if ( INSTALL_PREREQUISITE_LIBRARIES )
        message( FATAL_ERROR
            "INSTALL_PREREQUISITE_LIBRARIES=ON is not compatible with BUILD_PYPI on Apple: "
            "conda libraries would be duplicated into the wheel bundle "
            "(see audit J2a, section 8.1)")
    endif()
endif()

# --- Python detection: if several versions installed, select one with all the required packages installed

set(PYTHON_PREFERED_VERSION "3.9" CACHE STRING "Select a Python version: it should be installed with all packages required for CloudCompare (pybind11, numpy)")
set_property(CACHE PYTHON_PREFERED_VERSION PROPERTY STRINGS "3.9" "3.10" "3.11" "3.12" "3.13" "3.14")

message(STATUS "  python prefered version: " ${PYTHON_PREFERED_VERSION})

cmake_policy(SET CMP0094 NEW)
set(Python_ADDITIONAL_VERSIONS ${PYTHON_PREFERED_VERSION}) # priority to this version 
find_package (Python3 COMPONENTS Interpreter Development)

message(STATUS "  python executable: " ${Python3_EXECUTABLE})
message(STATUS "  python version: " ${Python3_VERSION})
message(STATUS "  check match for ${PYTHON_PREFERED_VERSION}.x")
if(NOT ${Python3_VERSION} MATCHES "${PYTHON_PREFERED_VERSION}\\..")
    message(SEND_ERROR "no Python found matching ${PYTHON_PREFERED_VERSION}.x")
else()
    message(STATUS "Python found ${Python3_VERSION} matches prefered version ${PYTHON_PREFERED_VERSION}.x")
    message(STATUS "  Python3_LIBRARIES:" ${Python3_LIBRARIES})
    message(STATUS "  Python3_INCLUDE_DIRS" ${Python3_INCLUDE_DIRS})
endif()

# --- pybind11 detection
find_package(pybind11 CONFIG REQUIRED)

message( STATUS "pybind11_VERSION: ${pybind11_VERSION}")
message( STATUS "pybind11_LIBRARIES: ${pybind11_LIBRARIES}")
message( STATUS "pybind11_DEFINITIONS: ${pybind11_DEFINITIONS}")
message( STATUS "pybind11_INCLUDE_DIR: ${pybind11_INCLUDE_DIR}")
message( STATUS "pybind11_INCLUDE_DIRS: ${pybind11_INCLUDE_DIRS}")

# --- ----------------------------------------------------------
# --- target pybind11 library: Python module cloudComPy

project( _cloudComPy LANGUAGES CXX VERSION 2.12.0 )

if (WIN32)
    add_library( ${PROJECT_NAME} SHARED)
else()
    add_library( ${PROJECT_NAME} MODULE)
endif()

if (WIN32)
    target_link_libraries( ${PROJECT_NAME}
	PUBLIC pybind11::module
    PRIVATE
    PYCC_LIB
    CCAppCommon
    Qt6::Core
    Qt6::Gui
    Qt6::Widgets
    Qt6::OpenGL
    Qt6::PrintSupport
	)
else()
    target_link_libraries( ${PROJECT_NAME}
	PUBLIC pybind11::module
    PYCC_LIB
    CCAppCommon
    Qt6::Core
    Qt6::Gui
    Qt6::Widgets
    Qt6::OpenGL
    Qt6::PrintSupport
	)
endif()

set_property(TARGET ${PROJECT_NAME} PROPERTY AUTOMOC ON)

target_sources( ${PROJECT_NAME}
    PRIVATE
    ${CMAKE_CURRENT_LIST_DIR}/cloudComPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/colorsPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ScalarFieldPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ccGenericCloudPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ccOctreePy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ccPointCloudPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ccMeshPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ccPrimitivesPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ccPolylinePy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/distanceComputationToolsPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/geometricalAnalysisToolsPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/registrationToolsPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/cloudSamplingToolsPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ccFacetPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ccSensorPy.cpp
    ${CMAKE_CURRENT_LIST_DIR}/NeighbourhoodPy.cpp
    )

target_include_directories( ${PROJECT_NAME} PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/../pyAPI
    ${CMAKE_CURRENT_SOURCE_DIR}/../CloudCompare/ccViewer
    ${CCCoreLib_SOURCE_DIR}/include
    ${QCC_DB_LIB_SOURCE_DIR}
    )

pybind11_extension( ${PROJECT_NAME} )

if(NOT MSVC AND NOT ${CMAKE_BUILD_TYPE} MATCHES Debug|RelWithDebInfo)
    # Strip unnecessary sections of the binary on Linux/macOS
    pybind11_strip( ${PROJECT_NAME} )
endif()

set_target_properties(${PROJECT_NAME} PROPERTIES CXX_VISIBILITY_PRESET "hidden"
                                      		  	 CUDA_VISIBILITY_PRESET "hidden")

# --- environment scripts, with conda

if (APPLE)
	set (ENV_SCRIPTS condaCloud.zsh)
else()
	set (ENV_SCRIPTS condaCloud.sh)
endif()

option(USE_CONDA_PACKAGES "Use Conda packages and environment for build: add commands for set/unset run environment" OFF)

# --- Python scripts with added functions

set(PYTHONAPI_SCRIPTS
	minimalBoundingBox.py
    ${CMAKE_CURRENT_BINARY_DIR}/__init__.py
	)

# --- PyPI build: used by plugins

if( BUILD_PYPI )
    set(IS_PYPI_BUILD 1)
    if ( APPLE )
        set(CLOUDCOMPY_IMPORT_PREFIX "")
    else()
        set(CLOUDCOMPY_IMPORT_PREFIX "cloudComPy.")
    endif()
else()
    set(IS_PYPI_BUILD 0)
    set(CLOUDCOMPY_IMPORT_PREFIX "")
endif()

# --- install

if( WIN32 )
    configure_file(__init__-Windows.py.in __init__.py @ONLY)
    if( BUILD_PYPI )
        install(TARGETS ${PROJECT_NAME} RUNTIME DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy )
        install(PROGRAMS ${PYTHONAPI_SCRIPTS} DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy )
    else()
        install(TARGETS ${PROJECT_NAME} RUNTIME DESTINATION CloudCompare )
        install(PROGRAMS ${PYTHONAPI_SCRIPTS} DESTINATION CloudCompare/cloudComPy )
    endif()
elseif( APPLE )
    configure_file(__init__-macOS.py.in __init__.py @ONLY)
	message( STATUS "install MacOS PYTHON : ${CMAKE_INSTALL_PREFIX}/cloudComPy/CloudCompare/CloudCompare.app/Contents/Frameworks" )
	install(TARGETS ${PROJECT_NAME} LIBRARY DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy/CloudCompare/CloudCompare.app/Contents/Frameworks )
	install(PROGRAMS ${PYTHONAPI_SCRIPTS} DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy )	
else()
    configure_file(__init__-Linux.py.in __init__.py @ONLY)
    message(STATUS "INSTALL_Linux_PYTHON: " ${CMAKE_INSTALL_PREFIX}/cloudComPy)
    install(TARGETS ${PROJECT_NAME} LIBRARY DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy )
    install(PROGRAMS ${PYTHONAPI_SCRIPTS} DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy)
    if( BUILD_PYPI )
        install(PROGRAMS ${ENV_SCRIPTS} DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy )
    else()
        install(PROGRAMS ${ENV_SCRIPTS} DESTINATION ${CMAKE_INSTALL_BINDIR} )
    endif()
endif()

if(WIN32)
    #if( NOT INSTALL_PREREQUISITE_LIBRARIES )
    if( INSTALL_PREREQUISITE_LIBRARIES )

        # OCCT_DLL_FILES below is version-aware (J3c1, replaces guard G2 of
        # audit J2a section 8.1): TKDESTEP with OPENCASCADE_78_OR_NEWER,
        # legacy TKSTEP* names otherwise; oneTBB (2021+) renames tbb.dll
        # to tbb12.dll, ship what the environment provides.

        if ( PLUGIN_IO_QRDB )
            message( STATUS "rdblib.dll ${CMAKE_CURRENT_BINARY_DIR}/../_deps/rdb_sdk-src/library/rdblib.dll")
            if( BUILD_PYPI )
                install( FILES ${CMAKE_CURRENT_BINARY_DIR}/../_deps/rdb_sdk-src/library/rdblib.dll DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy )
            else()
                install( FILES ${CMAKE_CURRENT_BINARY_DIR}/../_deps/rdb_sdk-src/library/rdblib.dll DESTINATION CloudCompare )
            endif()
        endif()

        if ( PLUGIN_IO_QSTEP )
            if( OPENCASCADE_78_OR_NEWER )
                # OpenCASCADE 7.8+: TKSTEP, TKSTEPAttr, TKSTEP209 and TKSTEPBase
                # merged into TKDESTEP (mirrors the plugin qStepCADImport).
                set( OCCT_STEP_DLLS ${OPENCASCADE_DLL_DIR}/TKDESTEP.dll )
            else()
                set( OCCT_STEP_DLLS
                    ${OPENCASCADE_DLL_DIR}/TKSTEP.dll
                    ${OPENCASCADE_DLL_DIR}/TKSTEPAttr.dll
                    ${OPENCASCADE_DLL_DIR}/TKSTEP209.dll
                    ${OPENCASCADE_DLL_DIR}/TKSTEPBase.dll )
            endif()
            if( EXISTS "${OPENCASCADE_TBB_DLL_DIR}/tbb12.dll" )
                set( OCCT_TBB_DLLS ${OPENCASCADE_TBB_DLL_DIR}/tbb12.dll )
            else()
                set( OCCT_TBB_DLLS ${OPENCASCADE_TBB_DLL_DIR}/tbb.dll )
            endif()
            set( OCCT_DLL_FILES
                ${OCCT_STEP_DLLS}
                ${OPENCASCADE_DLL_DIR}/TKShHealing.dll
                ${OPENCASCADE_DLL_DIR}/TKTopAlgo.dll
                ${OPENCASCADE_DLL_DIR}/TKGeomAlgo.dll
                ${OPENCASCADE_DLL_DIR}/TKBRep.dll
                ${OPENCASCADE_DLL_DIR}/TKGeomBase.dll
                ${OPENCASCADE_DLL_DIR}/TKG3D.dll
                ${OPENCASCADE_DLL_DIR}/TKG2D.dll
                ${OPENCASCADE_DLL_DIR}/TKMath.dll
                ${OPENCASCADE_DLL_DIR}/TKernel.dll
                ${OPENCASCADE_DLL_DIR}/TKXSBase.dll
                ${OPENCASCADE_DLL_DIR}/TKMesh.dll
                ${OCCT_TBB_DLLS}
                ${OPENCASCADE_TBB_DLL_DIR}/tbbmalloc.dll
            )
            message( STATUS "OCCT_DLL_FILES ${OCCT_DLL_FILES}")
            if( BUILD_PYPI )
                install( FILES ${OCCT_DLL_FILES} DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy )
            else()
                install( FILES ${OCCT_DLL_FILES} DESTINATION CloudCompare )
            endif()
        endif()

        if( PLUGIN_STANDARD_QPCL )
            set( PCL_LIBRARIES_DIR ${PCL_DIR}/../bin )
            message( STATUS PCL_LIBRARIES_DIR ${PCL_LIBRARIES_DIR} )
            set ( PCL_DLL_FILES
                ${PCL_LIBRARIES_DIR}/pcl_common.dll
                ${PCL_LIBRARIES_DIR}/pcl_features.dll
                ${PCL_LIBRARIES_DIR}/pcl_filters.dll
                ${PCL_LIBRARIES_DIR}/pcl_io.dll
                ${PCL_LIBRARIES_DIR}/pcl_io_ply.dll
                ${PCL_LIBRARIES_DIR}/pcl_kdtree.dll
                ${PCL_LIBRARIES_DIR}/pcl_keypoints.dll
                ${PCL_LIBRARIES_DIR}/pcl_ml.dll
                ${PCL_LIBRARIES_DIR}/pcl_octree.dll
                ${PCL_LIBRARIES_DIR}/pcl_recognition.dll
                ${PCL_LIBRARIES_DIR}/pcl_registration.dll
                ${PCL_LIBRARIES_DIR}/pcl_sample_consensus.dll
                ${PCL_LIBRARIES_DIR}/pcl_search.dll
                ${PCL_LIBRARIES_DIR}/pcl_segmentation.dll
                ${PCL_LIBRARIES_DIR}/pcl_stereo.dll
                ${PCL_LIBRARIES_DIR}/pcl_surface.dll
                ${PCL_LIBRARIES_DIR}/pcl_tracking.dll
            )
            if ( BUILD_PYPI )
                install( FILES ${PCL_DLL_FILES} DESTINATION ${CMAKE_INSTALL_PREFIX}/cloudComPy )
            else()
                install( FILES ${PCL_DLL_FILES} DESTINATION CloudCompare )
            endif()
        endif()
        
    endif()
endif()

# --- plugins

if ( PLUGIN_STANDARD_QM3C2 )
    add_subdirectory( M3C2 )
endif()
if ( PLUGIN_STANDARD_QCANUPO )
    add_subdirectory( Canupo )
endif()
if ( PLUGIN_STANDARD_QPCV )
    add_subdirectory( PCV )
endif()
if ( PLUGIN_STANDARD_QHPR )
    add_subdirectory( HPR )
endif()
if ( PLUGIN_STANDARD_QMESH_BOOLEAN )
    add_subdirectory( MeshBoolean )
endif()
if ( PLUGIN_STANDARD_QRANSAC_SD )
    add_subdirectory( RANSAC_SD )
endif()
if ( PLUGIN_STANDARD_QPCL )
    add_subdirectory( PCL )
endif()
if ( PLUGIN_STANDARD_QCSF )
    add_subdirectory( CSF )
endif()
if ( PLUGIN_STANDARD_QSRA )
    add_subdirectory( SRA )
endif()
if ( PLUGIN_STANDARD_QPOISSON_RECON )
    add_subdirectory( PoissonRecon )
endif()
if ( PLUGIN_STANDARD_QCORK )
    add_subdirectory( Cork )
endif()
if ( PLUGIN_STANDARD_QHOUGH_NORMALS )
    add_subdirectory( HoughNormals )
endif()

# --- Guard G5 (audit J2a, section 8.4):
# an explicitly-set pre-allocated path variable must point to an existing
# file or directory: catch dead or stale conda trees at configure time,
# instead of late link/import errors (J1b GDAL version lesson).
# Only checks variables explicitly provided; autodetection unaffected.
foreach( _VAR IN ITEMS
    GDAL_INCLUDE_DIR GDAL_LIBRARY
    XercesC_INCLUDE_DIR XercesC_LIBRARY_RELEASE XercesC_LIBRARY_DEBUG
    LASZIP_INCLUDE_DIR LASZIP_LIBRARY
    ZLIB_INCLUDE_DIR ZLIB_LIBRARY_RELEASE
    DRACO_LIBRARIES EIGEN_ROOT_DIR
    MPFR_INCLUDE_DIR MPFR_LIBRARIES
    GMP_INCLUDE_DIR GMP_LIBRARIES
    MPIR_INCLUDE_DIR MPIR_RELEASE_LIBRARY_FILE
    CORK_RELEASE_LIBRARY_FILE LIBIGL_RELEASE_LIBRARY_FILE
    FBX_SDK_INCLUDE_DIR FBX_SDK_LIBRARY_FILE
    OPENCASCADE_INC_DIR OPENCASCADE_LIB_DIR OPENCASCADE_DLL_DIR )
    if ( DEFINED ${_VAR} AND NOT "${${_VAR}}" STREQUAL "" AND NOT "${${_VAR}}" MATCHES "-NOTFOUND$" )
        if ( NOT EXISTS "${${_VAR}}" )
            message( FATAL_ERROR
                "${_VAR} is set to '${${_VAR}}' which does not exist "
                "(see audit J2a, section 8.4)")
        endif()
    endif()
endforeach()
unset( _VAR )

# --- Guard G6 (audit J2a, section 8.5):
# when OPENCASCADE_78_OR_NEWER is explicitly set, check it agrees with the
# detected OpenCASCADE headers (silent when the version cannot be read).
if ( DEFINED OPENCASCADE_78_OR_NEWER AND DEFINED OPENCASCADE_INC_DIR )
    if ( EXISTS "${OPENCASCADE_INC_DIR}/OCCT_Version.hxx" )
        file( READ "${OPENCASCADE_INC_DIR}/OCCT_Version.hxx" _OCC_VERSION_HXX )
        string( REGEX MATCH "OCC_VERSION_MAJOR[ \t]+([0-9]+)" _OCC_MAJOR "${_OCC_VERSION_HXX}" )
        set( _OCC_MAJOR_NUM "${CMAKE_MATCH_1}" )
        string( REGEX MATCH "OCC_VERSION_MINOR[ \t]+([0-9]+)" _OCC_MINOR "${_OCC_VERSION_HXX}" )
        set( _OCC_MINOR_NUM "${CMAKE_MATCH_1}" )
        if ( _OCC_MAJOR AND _OCC_MINOR )
            if ( _OCC_MAJOR_NUM LESS 7 OR ( _OCC_MAJOR_NUM EQUAL 7 AND _OCC_MINOR_NUM LESS 8 ) )
                message( WARNING
                    "OPENCASCADE_78_OR_NEWER=${OPENCASCADE_78_OR_NEWER} but detected OpenCASCADE "
                    "is ${_OCC_MAJOR_NUM}.${_OCC_MINOR_NUM} (see audit J2a, section 8.5)")
            endif()
        endif()
        unset( _OCC_MAJOR )
        unset( _OCC_MINOR )
        unset( _OCC_MAJOR_NUM )
        unset( _OCC_MINOR_NUM )
        unset( _OCC_VERSION_HXX )
    endif()
endif()


