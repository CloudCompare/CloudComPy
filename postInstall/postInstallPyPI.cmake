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

message( STATUS "post install process ...")
# J3c3: the bundle of prerequisite libraries is part of the PyPI packaging:
# it always runs here, whatever BUILD_REFERENCE_DOC. The reference
# documentation follows BUILD_REFERENCE_DOC, captured at configure time by
# postInstall/CMakeLists.txt.
if (WIN32)
    message( STATUS "generate bundle (a few minutes, silent mode)...")
    # J3c3: the install script runs with the working directory of the
    # cmake caller : "cmake --install <build>" from the repo root in CI,
    # when the generated scripts live in <build>/postInstall. The historical
    # relative paths worked only when the install was launched from the
    # build directory (build.ps1: Set-Location <build>; cmake --install .).
    execute_process( COMMAND ${POSTINSTALL_BINARY_DIR}/genBundle.bat )
    if (BUILD_REFERENCE_DOC)
        message( STATUS "generate documentation (a few minutes, silent mode)...")
        execute_process( COMMAND ${POSTINSTALL_BINARY_DIR}/genSphinxDoc.bat )
    endif()
elseif( APPLE )
    execute_process( COMMAND pwd )
    message( STATUS "add libraries to bundle ...")
    execute_process( COMMAND python ${CMAKE_SOURCE_DIR}/CloudCompare/scripts/mac/bundle/libBundleCloudCompare.py ${CMAKE_INSTALL_PREFIX}/cloudComPy )
    # J3c3: the developer signature needs the CC_BUNDLE_SIGN environment
    # variable (certificate, set in the developer .zshrc). CI runners have no
    # certificate: skip the signature with an explicit message instead of
    # running signatureCloudCompare.py to failure (its exit code is ignored
    # by execute_process).
    if (DEFINED ENV{CC_BUNDLE_SIGN})
        message( STATUS "signature ...")
        execute_process( COMMAND python ${CMAKE_SOURCE_DIR}/CloudCompare/scripts/mac/bundle/signatureCloudCompare.py ${CMAKE_INSTALL_PREFIX}/cloudComPy )
    else()
        message( STATUS "signature skipped: CC_BUNDLE_SIGN not defined")
    endif()
    if (BUILD_REFERENCE_DOC)
        message( STATUS "generate documentation ...")
        execute_process( COMMAND chmod +x ${POSTINSTALL_BINARY_DIR}/genSphinxDoc.zsh )
        execute_process( COMMAND zsh ${POSTINSTALL_BINARY_DIR}/genSphinxDoc.zsh ERROR_QUIET )
    endif()
else()
    execute_process( COMMAND pwd )
    # J3c3: POSTINSTALL_BINARY_DIR is captured at configure time by
    # postInstall/CMakeLists.txt (install(CODE set(...))), valid for the scikit
    # wheel builds AND the plain BUILD_PYPI builds of the same layout.
    message( STATUS "generate bundle ... ${POSTINSTALL_BINARY_DIR}/genLinuxBundle.sh")
    execute_process( COMMAND bash ${POSTINSTALL_BINARY_DIR}/genLinuxBundle.sh )
    if (BUILD_REFERENCE_DOC)
        message( STATUS "generate documentation ... ${POSTINSTALL_BINARY_DIR}/genSphinxDoc.sh")
        execute_process( COMMAND bash ${POSTINSTALL_BINARY_DIR}/genSphinxDoc.sh )
    endif()
endif()
message( STATUS "... Done")
