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

message(STATUS "tests")

enable_testing()

# --- ------------
# --- target tests

set(PYTHONAPI_TEST_DIRECTORY "CloudComPyData" CACHE STRING "Directory path for tests to be created in your user directory, to store samples and generated data")
set(PYTHONAPI_EXTDATA_DIRECTORY "CloudComPyExternalData" CACHE STRING "Directory path for example files to be created in your user directory, to store downloaded external samples")
if(WIN32)
    set(USER_HOME "USERPROFILE")
else()
    set(USER_HOME "HOME")
endif()

# where to install the tests scripts
if( LINUX )
    set(PYTHONAPI_TEST_SCRIPTS_DIRECTORY cloudComPy/doc/PythonAPI_test)
else()
    if( BUILD_PYPI)
        set(PYTHONAPI_TEST_SCRIPTS_DIRECTORY ${CMAKE_INSTALL_PREFIX}/cloudComPy/doc/PythonAPI_test)
    else()
        set(PYTHONAPI_TEST_SCRIPTS_DIRECTORY doc/PythonAPI_test)
    endif()
endif()

# data sample generator and other utilities for test
configure_file(gendata.py.in gendata.py)
configure_file(DartConfiguration.tcl.in DartConfiguration.tcl)

# shell scripts to execute a test, a build or install step
if(WIN32)
    configure_file(execTest.bat.in execTest.bat)
    set(EXEC_TEST execTest.bat)
	set(EXEC_INSTALL_TEST execInstallTest.bat)
	set(ENV_INSTALL_TEST envPyCC.bat)
else()
    configure_file(execTest.sh.in execTest.sh)
    set(EXEC_TEST execTest.sh)
    set(EXEC_INSTALL_TEST execInstallTest.sh)
    set(ENV_INSTALL_TEST envPyCC.sh)
endif()

# list of tests
set(PYTHONAPI_TEST_SCRIPTS
    test001.py
    test002.py
    test003.py
    test004.py
    test005.py
    test006.py
    test007.py
    test008.py
    test009.py
    test010.py
    test011.py
    test012.py
    test013.py
    test014.py
    test015.py
    test016.py
    test017.py
    test018.py
    test019.py
    test020.py
    test021.py
    test022.py
    test023.py
    test024.py
    test025.py
    test026.py
    test027.py
    test028.py
    test029.py
    test030.py
    test031.py
    test032.py
    test033.py
    test034.py
    test035.py
    test036.py
    test037.py
    test038.py
    test039.py
    test040.py
    test041.py
    test042.py
    test043.py
    test044.py
    test045.py
    test046.py
    test047.py
    test048.py
    test049.py
    test050.py
    test051.py
    test052.py
    test053.py
    test054.py
    test055.py
    test056.py
    test057.py
    test058.py
    test059.py
    test060.py
    test061.py
    test062.py
    test063.py
    test064.py
    )

# list of tests that may skip cleanly (conditional plugin or missing data):
# a skipped test prints "Test skipped" and exits with status 0
# (j4c: test032 = PCV, pas de contexte OpenGL sous Windows headless)
set(PYTHONAPI_TEST_SKIPS
    test032.py
    test034.py
    test050.py
    test053.py
    test056.py
    test058.py
    test061.py
    test062.py
    test064.py
    )

# list of tests with an individual timeout in seconds ("script:seconds"),
# overriding the global Dart TimeOut of 40 s when a test is computation-heavy
# (test061, HoughNormals plugin: measured 56 s on macOS, 13 s on Windows)
set(PYTHONAPI_TEST_TIMEOUTS
    test061.py:80
    )

# get the individual timeout of a test script (empty if none)
function(pycc_timeout_of script result)
    set(${result} "" PARENT_SCOPE)
    foreach(entry IN LISTS PYTHONAPI_TEST_TIMEOUTS)
        string(REPLACE ":" ";" kv "${entry}")
        list(GET kv 0 name)
        if(name STREQUAL "${script}")
            list(GET kv 1 seconds)
            set(${result} "${seconds}" PARENT_SCOPE)
        endif()
    endforeach()
endfunction(pycc_timeout_of)

# list of utilities
set(PYTHONAPI_TEST_UTILITIES
    ${CMAKE_CURRENT_BINARY_DIR}/gendata.py
    ${CMAKE_CURRENT_BINARY_DIR}/DartConfiguration.tcl
    )

# the testfile of the install tree is generated from the test lists
if(WIN32)
    install(PROGRAMS ${CMAKE_CURRENT_BINARY_DIR}/DartTestfile.cmake
            DESTINATION ${PYTHONAPI_TEST_SCRIPTS_DIRECTORY}
            RENAME CTestTestfile.cmake
           )
else()
    install(PROGRAMS ${CMAKE_CURRENT_BINARY_DIR}/DartTestfile.cmake
            DESTINATION ${PYTHONAPI_TEST_SCRIPTS_DIRECTORY}
            RENAME DartTestfile.txt
           )
endif()

# files to install    
set(PYTHONAPI_TEST_FILES
    ${PYTHONAPI_TEST_UTILITIES}
    ${PYTHONAPI_TEST_SCRIPTS}
    )

install(PROGRAMS ${PYTHONAPI_TEST_FILES} ${ENV_INSTALL_TEST}
        DESTINATION ${PYTHONAPI_TEST_SCRIPTS_DIRECTORY}
       )

# the shell script executing a test is renamed a install step      
install(PROGRAMS ${EXEC_INSTALL_TEST}
        DESTINATION ${PYTHONAPI_TEST_SCRIPTS_DIRECTORY}
        RENAME ${EXEC_TEST}
       )

# --- define a function to simplify adding tests

function(do_test arg)
    add_test(NAME PYCC_${arg}
    COMMAND ${EXEC_TEST} ${arg}.py
    )
endfunction(do_test)

# register the tests (build tree) and build the testfile content for the install tree
set(DARTTESTFILE "")
foreach(script IN LISTS PYTHONAPI_TEST_SCRIPTS)
    get_filename_component(testname ${script} NAME_WE)
    do_test(${testname})
    string(APPEND DARTTESTFILE "add_test(PYCC_${testname} \"${EXEC_TEST}\" \"${script}\")\n")
    if(script IN_LIST PYTHONAPI_TEST_SKIPS)
        set_tests_properties(PYCC_${testname} PROPERTIES SKIP_REGULAR_EXPRESSION "Test skipped")
        string(APPEND DARTTESTFILE "set_tests_properties(PYCC_${testname} PROPERTIES SKIP_REGULAR_EXPRESSION \"Test skipped\")\n")
    endif()
    pycc_timeout_of(${script} testtimeout)
    if(testtimeout)
        set_tests_properties(PYCC_${testname} PROPERTIES TIMEOUT ${testtimeout})
        string(APPEND DARTTESTFILE "set_tests_properties(PYCC_${testname} PROPERTIES TIMEOUT ${testtimeout})\n")
    endif()
endforeach()

# keep the historical trailing blank line of the Unix testfile
if(NOT WIN32)
    string(APPEND DARTTESTFILE "\n")
endif()
file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/DartTestfile.cmake "${DARTTESTFILE}")

