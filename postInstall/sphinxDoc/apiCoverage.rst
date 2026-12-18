================================
API test coverage
================================

This table is generated from the CloudComPy sources: do not edit it.
Regenerate it from the source root with:

.. code-block:: sh

    sh postInstall/sphinxDoc/genApiCoverage.sh

Convention:

- a method is covered by a test when the test calls the method;
  an attribute or an enum member is covered when the test references it;
- for member names shared by several classes, a test is listed when the
  class is also referenced in the test; otherwise the test is marked
  with ``*`` (attribution by name only, methods inherited through
  subclasses are not resolved);
- a row with ``-`` is not covered by any test;
- calls inside conditional plugin blocks are counted even when the plugin
  is not built (the test skips these parts at runtime).

--------------------------------
Canupo
--------------------------------

6 members
(module functions)
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; Classify; test046
    function; initTrace_Canupo; -

CORE_CLOUD_SOURCES
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; MSC_FILE; -
    member; ORIGINAL; -
    member; OTHER; -
    member; SUBSAMPLED; -

--------------------------------
cloudComPy
--------------------------------

825 members
(module functions)
~~~~ 71 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; addToRenderScene; test051, test057
    function; computeApproxLocalDensity; test024
    function; computeCurvature; test003, test024
    function; computeFeature; test024
    function; computeLocalDensity; test024, test031
    function; computeMomentOrder1; test024
    function; computeNormals; test010*, test014*, test032*, test038*, test039*, test040*, test041*, test051*, test053*, test054*
    function; computeRoughness; test024
    function; ComputeVolume25D; test023
    function; deleteEntity; test011, test026, test042, test047
    function; ExtractConnectedComponents; test037, test042, test048
    function; extractPointsAlongSections; test052
    function; ExtractSlicesAndContours; test036, test037, test042
    function; filterBySFValue; test003, test055
    function; GetPointCloudRadius; test003
    function; getScalarType; test005, test042
    function; greet; -
    function; ICP; test010
    function; importFile; test020, test021, test040, test041, test051, test060, test062, test064
    function; initCC; -
    function; initCloudCompare; -
    function; interpolateScalarFieldsFrom; test044
    function; invertNormals; test014*
    function; isPluginCanupo; test046
    function; isPluginCork; test056
    function; isPluginCSF; test043
    function; isPluginDraco; test020
    function; isPluginFbx; test020
    function; isPluginHoughNormals; test061
    function; isPluginHPR; test033
    function; isPluginM3C2; test030
    function; isPluginMeshBoolean; test034
    function; isPluginPCL; test020, test038, test063
    function; isPluginPCV; test032
    function; isPluginPoissonRecon; test053
    function; isPluginRANSAC_SD; test035, test063
    function; isPluginSRA; test045
    function; LabelConnectedComponents; test049
    function; loadMesh; test020, test040
    function; loadPointCloud; test001, test002, test003, test004, test005, test006, test007, test008, test009, test010, test011, test012, test013, test014, test015, test016, test018, test019, test020, test021, test022, test023, test024, test029, test030, test031, test032, test033, test037, test038, test039, test040, test042, test043, test044, test046, test048, test049, test050, test051, test052, test054, test057, test061, test063
    function; loadPolyline; test007, test020, test021, test039, test052, test063
    function; MergeEntities; test048, test060
    function; RasterizeGeoTiffOnly; test025
    function; RasterizeToCloud; test025
    function; RasterizeToMesh; test025
    function; removeFromRenderScene; test051
    function; render; test051, test057
    function; SaveEntities; test003, test008, test009, test010, test011, test012, test014, test015, test019, test020, test021, test022, test024, test025, test026, test027, test029, test030, test032, test033, test034, test035, test036, test037, test038, test039, test041, test043, test044, test045, test046, test048, test052, test053, test054, test055, test056, test057, test059, test060, test061
    function; SaveMesh; test020, test021, test040
    function; SavePointCloud; test001, test002, test003, test006, test007, test016, test017, test018, test020, test031, test040, test045, test050
    function; setBackgroundColor; test051, test057
    function; setBackView; test051
    function; setBottomView; test051
    function; setCameraPos; test051
    function; setCenteredPerspectiveView; test051
    function; setColorScaleShowHistogram; test051
    function; setCustomView; test051
    function; setFrontView; test051
    function; setGlobalZoom; test051, test057
    function; setIsoView1; test051, test057
    function; setIsoView2; test051
    function; setLeftView; test051
    function; setOrthoView; test051
    function; setRightView; test051
    function; setTextDefaultCol; test051
    function; setTopView; test051
    function; setTraces; -
    function; setViewerPerspectiveView; -
    function; unfoldPointsAlongPolylines; test052
    function; zoomOnSelectedEntity; -

BoxNeighbourhood
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; axes; -
    attribute; center; test016
    attribute; dimensions; test016
    attribute; level; test016

CC_DIRECTION
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; X; -
    member; Y; -
    member; Z; -

CC_FILE_ERROR
~~~~ 18 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; CC_FERR_BAD_ARGUMENT; -
    member; CC_FERR_BAD_ENTITY_TYPE; test020
    member; CC_FERR_BROKEN_DEPENDENCY_ERROR; -
    member; CC_FERR_CANCELED_BY_USER; -
    member; CC_FERR_CONSOLE_ERROR; -
    member; CC_FERR_FILE_WAS_WRITTEN_BY_UNKNOWN_PLUGIN; -
    member; CC_FERR_MALFORMED_FILE; -
    member; CC_FERR_NO_ERROR; test001, test006, test014, test020, test031, test054
    member; CC_FERR_NO_LOAD; -
    member; CC_FERR_NO_SAVE; -
    member; CC_FERR_NOT_ENOUGH_MEMORY; -
    member; CC_FERR_NOT_IMPLEMENTED; -
    member; CC_FERR_READING; -
    member; CC_FERR_THIRD_PARTY_LIB_EXCEPTION; -
    member; CC_FERR_THIRD_PARTY_LIB_FAILURE; -
    member; CC_FERR_UNKNOWN_FILE; -
    member; CC_FERR_WRITING; -
    member; CC_FERR_WRONG_FILE_TYPE; -

CC_SENSOR_TYPE
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; GROUND_BASED_LIDAR; test041
    member; UNKNOWN_SENSOR; test063

CC_SHIFT_MODE
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; AUTO; test062
    member; FIRST_GLOBAL_SHIFT; -
    member; NO_GLOBAL_SHIFT; -
    member; XYZ; test001, test006, test007, test020, test052

CC_TYPES
~~~~ 41 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; ARRAY; -
    member; BOX; -
    member; CALIBRATED_IMAGE; -
    member; CAMERA_SENSOR; -
    member; CLIPPING_BOX; -
    member; CONE; -
    member; COORDINATESYSTEM; -
    member; CUSTOM_H_OBJECT; -
    member; CUSTOM_LEAF_OBJECT; -
    member; CYLINDER; test035
    member; DISH; -
    member; EXTRU; -
    member; FACET; -
    member; GBL_SENSOR; test041
    member; HIERARCHY_OBJECT; -
    member; IMAGE; -
    member; LABEL_2D; -
    member; MATERIAL_SET; -
    member; MESH; -
    member; MESH_GROUP; -
    member; NORMAL_INDEXES_ARRAY; -
    member; NORMALS_ARRAY; -
    member; OBJECT; -
    member; OLD_CYLINDER_ID; -
    member; PLANE; test035
    member; POINT_CLOUD; -
    member; POINT_KDTREE; -
    member; POINT_OCTREE; -
    member; POLY_LINE; -
    member; PRIMITIVE; -
    member; QUADRIC; -
    member; RGB_COLOR_ARRAY; -
    member; RGBA_COLOR_ARRAY; -
    member; SENSOR; -
    member; SPHERE; test035
    member; SUB_MESH; test060
    member; TEX_COORDS_ARRAY; -
    member; TORUS; -
    member; TRANS_BUFFER; -
    member; VIEWPORT_2D_LABEL; -
    member; VIEWPORT_2D_OBJECT; -

ccBBox
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; maxCorner; test026, test038
    method; minCorner; test026, test038

ccBox
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getDimensions; test063
    method; setDimensions; test063

ccColorScale
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getName; test001*, test002*, test003*, test007*, test009*, test011*, test014*, test018*, test035*, test038*, test041*, test060*, test063*
    method; getUuid; -
    method; insert; test057
    method; setName; test002*, test007*, test010*, test011*, test012*, test014*, test015*, test019*, test020*, test025*, test026*, test027*, test039*, test040*, test048*, test059*, test063*
    static; Create; test021*, test057, test063*

ccColorScalesManager
~~~~ 6 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; addScale; -
    method; getDefaultScale; test057
    method; getScale; -
    method; GetUniqueInstance; test057
    method; removeScale; -
    method; toPersistentSettings; -

ccCone
~~~~ 12 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getBottomCenter; test063
    method; getBottomRadius; test063
    method; getHeight; test063
    method; getLargeCenter; test063
    method; getLargeRadius; test063
    method; getSmallCenter; test063
    method; getSmallRadius; test063
    method; getTopCenter; test063
    method; getTopRadius; test063
    method; setBottomRadius; test063
    method; setHeight; test063
    method; setTopRadius; test063

ccCylinder
~~~~ 1 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; setRadius; test063

ccFacet
~~~~ 16 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; clone; test063
    method; getCenter; test021
    method; getContour; test021, test063
    method; getContourVertices; test021, test063
    method; getNormal; test021, test063
    method; getOriginPoints; test063
    method; getPlaneEquation; test021, test063
    method; getPolygon; test021, test063
    method; getRMS; test063
    method; getSurface; test021, test063
    method; invertNormal; test063
    method; setContour; test063
    method; setContourVertices; test063
    method; setOriginPoints; test063
    method; setPolygon; test063
    static; Create; test021, test057*, test063

ccGBLSensor
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getType; test041*, test063*
    method; getUncertainty; test041

ccGenericMesh
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; computeMeshArea; test055
    method; flagVerticesByType; test055
    method; samplePoints; test015*, test026*, test027*, test035*, test036*, test055*

ccGenericPointCloud
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; computeOctree; test013, test016
    method; deleteOctree; -
    method; getOctree; test013, test014
    method; getOwnBB; test026, test038

ccGenericPrimitive
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getTransformation; test012*, test035*, test038*
    method; getTypeName; test008

ccGLMatrix
~~~~ 10 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; FromToRotation; test026
    method; FromViewDirAndUpDir; test026
    method; Interpolate; test026
    method; inverse; test026, test027
    method; toQuaternion; test058
    method; transposed; test026
    method; xRotation; test026
    method; yRotation; test026
    method; zRotation; test026
    static; FromQuaternionAndTranslation; test058

ccGLMatrixd
~~~~ 10 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; FromToRotation; test026
    method; FromViewDirAndUpDir; test026
    method; Interpolate; test026
    method; inverse; test026, test027*
    method; toQuaternion; test058
    method; transposed; test026
    method; xRotation; test026
    method; yRotation; test026
    method; zRotation; test026
    static; FromQuaternionAndTranslation; test058

ccGLMatrixParams1_double
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; alpha_rad; test026*, test041*, test058*
    attribute; axis3D; test026*, test041*, test058*
    attribute; t3D; test026*, test035*, test041*

ccGLMatrixParams1_float
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; alpha_rad; test026*, test041*, test058*
    attribute; axis3D; test026*, test041*, test058*
    attribute; t3D; test026*, test035*, test041*

ccGLMatrixParams2_double
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; phi_rad; test026*
    attribute; psi_rad; test026*
    attribute; t3D; test026*, test035*, test041*
    attribute; theta_rad; test026*

ccGLMatrixParams2_float
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; phi_rad; test026*
    attribute; psi_rad; test026*
    attribute; t3D; test026*, test035*, test041*
    attribute; theta_rad; test026*

ccGLMatrixTpl_double
~~~~ 18 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; clearTranslation; -
    method; data; test026*
    method; FromToRotation; test026*
    method; FromViewDirAndUpDir; test026*
    method; getColumn; -
    method; getParameters1; test026*, test035*, test041*, test058*
    method; getParameters2; test026*
    method; initFromParameters; test009*, test010*, test011*, test012*, test022*, test026*, test027*, test032*, test034*, test035*, test036*, test038*, test048*, test056*, test058*, test059*, test060*, test063*
    method; Interpolate; test026*
    method; inverse; test026*, test027*
    method; invert; -
    method; toString; test010*, test026*, test059*, test063*
    method; transpose; -
    method; transposed; test026*
    method; xRotation; test026*
    method; yRotation; test026*
    method; zRotation; test026*
    static; fromString; test026*

ccGLMatrixTpl_float
~~~~ 19 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; clearTranslation; -
    method; data; test026*
    method; FromToRotation; test026*
    method; FromViewDirAndUpDir; test026*
    method; getColumn; -
    method; getParameters1; test026*, test035*, test041*, test058*
    method; getParameters2; test026*
    method; initFromParameters; test009*, test010*, test011*, test012*, test022*, test026*, test027*, test032*, test034*, test035*, test036*, test038*, test048*, test056*, test058*, test059*, test060*, test063*
    method; Interpolate; test026*
    method; inverse; test026*, test027*
    method; invert; -
    method; toString; test010*, test026*, test059*, test063*
    method; transpose; -
    method; transposed; test026*
    method; xRotation; test026*
    method; yRotation; test026*
    method; zRotation; test026*
    static; fromDouble; test027
    static; fromString; test026*

ccHObject
~~~~ 23 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; addChild; test020, test026, test027, test055
    method; colorsShown; -
    method; countRef; test047
    method; decRef; test047
    method; getChild; test060
    method; getChildCountRecursive; -
    method; getChildrenNumber; test060
    method; getClassID; test041
    method; getGLTransformationHistory; test026*, test059*
    method; getName; test001*, test002*, test003*, test007*, test009*, test011*, test014*, test018*, test035*, test038*, test041*, test060*, test063*
    method; getParent; -
    method; hasColors; test014*, test029*
    method; hasNormals; test014*, test038*
    method; hasScalarFields; test001*, test002*, test038*, test063*
    method; incRef; test047
    method; isA; test035, test060
    method; isKindOf; -
    method; normalsShown; -
    method; setName; test002*, test007*, test010*, test011*, test012*, test014*, test015*, test019*, test020*, test025*, test026*, test027*, test039*, test040*, test048*, test059*, test063*
    method; sfShown; -
    method; showColors; test037, test042
    method; showNormals; test051
    method; showSF; -

ccMesh
~~~~ 23 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; applyRigidTransformation; test010*, test011, test012*, test026*, test027*, test038*, test059*, test060*
    method; clearTriNormals; -
    method; cloneMesh; test011, test059
    method; computeMeshVolume; test055
    method; computeNormals; test010*, test014, test032*, test038*, test039, test040, test041*, test051*, test053*, test054*
    method; crop2D; test007*, test021*, test039, test063
    method; flipTriangles; test055
    method; getAssociatedCloud; test009*, test011, test016*, test019*, test020, test026*, test032*, test040, test055, test060*, test063, test064*
    method; getBoundingBox; test007*, test013*, test016*
    method; getGLTransformationHistory; test026*, test059*
    method; getTriangleVertIndexes; test011, test060*
    method; hasNormals; test014, test038*
    method; hasTriNormals; test064
    method; IndexesToNpArray; test011
    method; IndexesToNpArray_copy; test011
    method; invertNormals; test014
    method; laplacianSmooth; test011
    method; scale; test001*, test026*, test027*, test059*
    method; size; test001*, test003*, test004*, test005*, test007*, test008*, test009*, test011, test015, test016*, test018*, test019*, test020, test026*, test027*, test033*, test034*, test038*, test041*, test042*, test043*, test045*, test047*, test052*, test055, test056*, test060*, test062*, test063, test064*
    method; subdivide; test011
    method; translate; test001*, test006*, test023*, test059*
    static; triangulate; test011, test014, test015, test020, test039, test040, test055, test063
    static; triangulateTwoPolylines; -

ccPlane
~~~~ 6 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getCenter; test021*
    method; getEquation; test012
    method; getNormal; test021*, test063
    method; setXWidth; test063
    method; setYWidth; test063
    static; Fit; test012, test014

ccPointCloud
~~~~ 67 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; addScalarField; test017, test019, test030, test045, test063
    method; applyRigidTransformation; test010*, test011*, test012*, test026, test027*, test038*, test059*, test060*
    method; applyScalarFieldGaussianFilter; test003
    method; changeColorLevels; test029
    method; cloneThis; test010, test026, test027, test035, test036, test038, test055
    method; colorize; test029
    method; colorsFromNPArray_copy; test029
    method; colorsToNpArray; test029
    method; colorsToNpArrayCopy; test029
    method; computeGravityCenter; test001, test020
    method; computeScalarFieldGradient; test003
    method; convertCurrentScalarFieldToColors; test029
    method; convertNormalToDipDirSFs; test014
    method; convertNormalToRGB; test014, test040
    method; convertRGBToGreyScale; test029
    method; coordsFromNPArray_copy; test017, test025, test026, test030, test031, test045, test047, test053
    method; crop2D; test007*, test021*, test039*, test063*
    method; deleteAllScalarFields; test063
    method; deleteScalarField; test063
    method; enhanceRGBWithIntensitySF; test029
    method; exportCoordToSF; test002, test003, test005, test018, test020, test025, test029, test031, test039, test040, test044, test051, test052, test053, test055, test057, test063
    method; exportNormalToSF; test014, test054
    method; filterPointsByScalarValue; test019
    method; fuse; test019, test035, test036
    method; getCurrentDisplayedScalarField; test063
    method; getCurrentDisplayedScalarFieldIndex; test063
    method; getCurrentInScalarField; test003
    method; getCurrentOutScalarField; test003
    method; getNumberOfScalarFields; test001, test002, test003, test010, test029, test030, test032, test055
    method; getScalarField; test001, test002, test003, test005, test010, test014, test017, test018, test020, test022, test030, test041, test045, test046, test049, test054, test055, test057
    method; getScalarFieldDic; test002, test003, test014, test018, test020, test022, test024, test030, test032, test038, test040, test044, test045, test046, test054, test055, test063
    method; getScalarFieldName; test001, test002, test003
    method; getSensors; test041
    method; hasColors; test014*, test029*
    method; hasNormals; test014*, test038*
    method; hasScalarFields; test001*, test002*, test038*, test063*
    method; interpolateColorsFrom; test029
    method; normalsFromNpArrayCopy; test054
    method; normalsToNpArrayCopy; test054
    method; orientNormalsTowardViewPoint; test014
    method; orientNormalsWithFM; test014
    method; orientNormalsWithMST; test014
    method; partialClone; test019
    method; renameScalarField; test032
    method; reserve; test026
    method; resize; -
    method; scale; test001*, test026, test027*, test059*
    method; setColor; test029
    method; setColorGradient; test029
    method; setColorGradientBanded; test029
    method; setColorGradientDefault; test029
    method; setCurrentDisplayedScalarField; test029, test051, test052, test057, test063
    method; setCurrentInScalarField; test003
    method; setCurrentOutScalarField; test003, test055
    method; setCurrentScalarField; test019, test051, test052, test057
    method; sfBilateralFilter; test003
    method; sfFromColor; test029
    method; sfSplitCloud; test003
    method; shiftPointsAlongNormals; test055
    method; showSFColorsScale; test051
    method; shrinkToFit; test026
    method; size; test001*, test003*, test004*, test005*, test007*, test008*, test009*, test011*, test015*, test016*, test018*, test019*, test020*, test026, test027*, test033*, test034*, test038*, test041*, test042*, test043*, test045, test047, test052*, test055*, test056*, test060*, test062*, test063*, test064*
    method; toNpArray; test005, test006
    method; toNpArrayCopy; test002*, test004*, test005*, test022*, test054*, test062*, test063*, test064*
    method; translate; test001*, test006*, test023*, test059*
    method; unallocateColors; test029
    method; unallocateNorms; test014

ccPolyline
~~~~ 10 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; computeLength; test007
    method; generateOrthoSections; test052
    method; getName; test001*, test002*, test003*, test007*, test009*, test011*, test014*, test018*, test035*, test038*, test041*, test060*, test063
    method; is2DMode; test007
    method; samplePoints; test015*, test026, test027, test035*, test036*, test055
    method; segmentCount; test007
    method; set2DMode; test007
    method; setName; test002*, test007*, test010*, test011*, test012*, test014*, test015*, test019*, test020*, test025*, test026, test027, test039*, test040*, test048*, test059*, test063
    method; size; test001*, test003*, test004*, test005*, test007*, test008*, test009*, test011*, test015*, test016*, test018*, test019*, test020*, test026, test027, test033*, test034*, test038*, test041*, test042*, test043*, test045*, test047, test052*, test055, test056*, test060*, test062*, test063, test064*
    method; smoothChaikin; test007

ccScalarField
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; isSerializable; test063
    method; setColorScale; test057

ccSensor
~~~~ 7 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; addPosition; test063
    method; ComputeScatteringAngles; test041
    method; getGraphicScale; test041, test063
    method; getRigidTransformation; test041, test063
    method; getType; test041*, test063
    method; setGraphicScale; test063
    method; setRigidTransformation; test063

ccShiftedObject
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getGlobalScale; -
    method; getGlobalShift; test006, test052
    method; isShifted; test006
    method; setGlobalScale; -
    method; setGlobalShift; -

ccSphere
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getRadius; test035, test063
    method; setRadius; test063

ccSubMesh
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getAssociatedCloud; test009*, test011*, test016*, test019*, test020*, test026*, test032*, test040*, test055*, test060*, test063*, test064*
    method; getAssociatedMesh; -
    method; getBoundingBox; test007*, test013*, test016*
    method; getTriangleVertIndexes; test011*, test060*
    method; size; test001*, test003*, test004*, test005*, test007*, test008*, test009*, test011*, test015*, test016*, test018*, test019*, test020*, test026*, test027*, test033*, test034*, test038*, test041*, test042*, test043*, test045*, test047*, test052*, test055*, test056*, test060*, test062*, test063*, test064*

CellDescriptor
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; center; test016*
    attribute; index; -

CLONE_WARNINGS
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; WRN_OUT_OF_MEM_FOR_COLORS; -
    member; WRN_OUT_OF_MEM_FOR_FWF; -
    member; WRN_OUT_OF_MEM_FOR_NORMALS; -
    member; WRN_OUT_OF_MEM_FOR_SFS; -

Cloud2CloudDistancesComputationParams
~~~~ 13 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; CPSet; -
    attribute; kNNForLocalModel; -
    attribute; localModel; -
    attribute; maxSearchDist; -
    attribute; maxThreadCount; test009, test010, test022*
    attribute; multiThread; -
    attribute; octreeLevel; test009, test010, test022*
    attribute; radiusForLocalModel; -
    attribute; resetFormerDistances; -
    attribute; reuseExistingLocalModels; -
    attribute; useSphericalSearchForLocalModel; -
    method; getSplitDistance; test063
    method; setSplitDistances; test009, test063

Cloud2MeshDistancesComputationParams
~~~~ 8 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; CPSet; -
    attribute; flipNormals; -
    attribute; maxSearchDist; -
    attribute; maxThreadCount; test009, test010*, test022
    attribute; multiThread; -
    attribute; octreeLevel; test009, test010*, test022
    attribute; signedDistances; -
    attribute; useDistanceMap; -

CloudSamplingTools
~~~~ 8 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    static; noiseFilter; test019
    static; resampleCloudSpatially; test019
    static; resampleCloudWithOctree; test019
    static; resampleCloudWithOctreeAtLevel; test019
    static; sorFilter; test019
    static; subsampleCloudRandomly; test019
    static; subsampleCloudWithOctree; test019
    static; subsampleCloudWithOctreeAtLevel; test019

CONVERGENCE_TYPE
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; MAX_ERROR_CONVERGENCE; -
    member; MAX_ITER_CONVERGENCE; -

CurvatureType
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; GAUSSIAN_CURV; test003, test024
    member; MEAN_CURV; test024
    member; NORMAL_CHANGE_RATE; test024

CylindricalNeighbourhood
~~~~ 6 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; center; test016
    attribute; dir; -
    attribute; level; test016
    attribute; maxHalfLength; test016
    attribute; onlyPositiveDir; -
    attribute; radius; test016, test044*

DEFAULT_SCALES
~~~~ 16 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; ABS_NORM_GREY; -
    member; BGYR; -
    member; BROWN_YELLOW; -
    member; BWR; -
    member; CIVIDIS; -
    member; DIP_BRYW; -
    member; DIP_DIR_REPEAT; -
    member; GREY; -
    member; HIGH_CONTRAST; -
    member; HSV_360_DEG; -
    member; RW; -
    member; RY; -
    member; TOPO_LANDSERF; -
    member; VERTEX_QUALITY; -
    member; VIRIDIS; test057
    member; YELLOW_BROWN; test045

Density
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; DENSITY_2D; test024
    member; DENSITY_3D; test024, test031
    member; DENSITY_KNN; test024

DEPENDENCY_FLAGS
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; DP_DELETE_OTHER; -
    member; DP_NONE; test026
    member; DP_NOTIFY_OTHER_ON_DELETE; -
    member; DP_NOTIFY_OTHER_ON_UPDATE; -
    member; DP_PARENT_OF_OTHER; -

DgmOctree
~~~~ 32 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; computeCellCenter; test016
    method; findBestLevelForAGivenCellNumber; test016
    method; findBestLevelForAGivenNeighbourhoodSizeExtraction; test016
    method; findBestLevelForAGivenPopulationPerCell; test016
    method; findNearestNeighborsStartingFromCell; -
    method; findNeighborsInASphereStartingFromCell; -
    method; findPointNeighbourhood; test016
    method; findTheNearestNeighborStartingFromCell; -
    method; GenerateTruncatedCellCode; test016
    method; getBoundingBox; test007*, test013*, test016*
    method; getCellCode; -
    method; getCellCodes; test016
    method; getCellCodesAndIndexes; test016
    method; getCellDistanceFromBorders; test016
    method; getCellIndexes; test016
    method; getCellNumber; test016
    method; getCellPos; test016
    method; getCellSize; test016
    method; getMaxFillIndexes; test016
    method; getMinFillIndexes; test016
    method; getNumberOfProjectedPoints; test013, test014, test016
    method; getOctreeMaxs; test016
    method; getOctreeMins; test016
    method; getPointsInBoxNeighbourhood; test016
    method; getPointsInCell; test016
    method; getPointsInCellByCellIndex; test016
    method; getPointsInCellsWithSortedCellCodes; -
    method; getPointsInCylindricalNeighbourhood; test016
    method; getPointsInCylindricalNeighbourhoodProgressive; -
    method; getPointsInSphericalNeighbourhood; test016
    method; getTheCellPosWhichIncludesThePoint; test016
    method; getTheCellPosWhichIncludesThePointInbBounds; test016

DistanceComputationTools
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    static; computeApproxCloud2CloudDistance; test009, test010
    static; computeApproxCloud2MeshDistance; test009
    static; computeCloud2CloudDistances; test009, test010
    static; computeCloud2MeshDistances; test009, test022
    static; determineBestOctreeLevel; test009, test010, test022

EdgeConnectivityStats
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; edgesCount; test055
    attribute; edgesNotShared; test055
    attribute; edgesSharedByMore; -
    attribute; edgesSharedByTwo; -

EmptyCellFillOption
~~~~ 7 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; FILL_AVERAGE_HEIGHT; -
    member; FILL_CUSTOM_HEIGHT; test025
    member; FILL_MAXIMUM_HEIGHT; test025
    member; FILL_MINIMUM_HEIGHT; -
    member; INTERPOLATE_DELAUNAY; test023, test025
    member; KRIGING; -
    member; LEAVE_EMPTY; -

EnvelopeType
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; ENV_FULL; -
    member; ENV_LOWER; -
    member; ENV_UPPER; -

ErrorCode
~~~~ 8 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; InvalidInput; -
    member; NoError; test019
    member; NotEnoughMemory; -
    member; NotEnoughPoints; -
    member; OctreeComputationFailed; -
    member; ProcessCancelledByUser; -
    member; ProcessFailed; -
    member; UnhandledCharacteristic; -

ExportableFields
~~~~ 8 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; PER_CELL_AVG_HEIGHT; -
    member; PER_CELL_COUNT; -
    member; PER_CELL_HEIGHT; -
    member; PER_CELL_HEIGHT_RANGE; -
    member; PER_CELL_HEIGHT_STD_DEV; -
    member; PER_CELL_INVALID; -
    member; PER_CELL_MAX_HEIGHT; -
    member; PER_CELL_MIN_HEIGHT; -

GenericIndexedMesh
~~~~ 1 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; getTriangleVertIndexes; test011*, test060*

GeometricalAnalysisTools
~~~~ 1 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    static; FlagDuplicatePoints; test019

GeomFeature
~~~~ 14 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; Anisotropy; test024
    member; EigenEntropy; test024
    member; EigenValue1; test024
    member; EigenValue2; test024
    member; EigenValue3; -
    member; EigenValuesSum; test024
    member; Linearity; test024
    member; Omnivariance; test024
    member; PCA1; test024
    member; PCA2; test024
    member; Planarity; test024
    member; Sphericity; test024
    member; SurfaceVariation; test024
    member; Verticality; test024

ICPres
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; aligned; test010
    attribute; finalPointCount; -
    attribute; finalRMS; -
    attribute; finalScale; -
    attribute; transMat; test010

IndexAndCode
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; theCode; test016
    attribute; theIndex; test016
    static; indexComp; -

INTERPOL_ALGO
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; AVERAGE; -
    member; MEDIAN; -
    member; NORMAL_DIST; test044

INTERPOL_METHOD
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; K_NEAREST_NEIGHBORS; -
    member; NEAREST_NEIGHBOR; -
    member; RADIUS; test044

interpolatorParameters
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; algos; test044
    attribute; knn; -
    attribute; method; test044
    attribute; radius; test016*, test044
    attribute; sigma; test044

LOCAL_MODEL_TYPES
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; LS; -
    member; NO_MODEL; -
    member; QUADRIC; -
    member; TRI; -

NearestNeighboursSearchStruct
~~~~ 10 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; alreadyVisitedNeighbourhoodSize; -
    attribute; cellCenter; -
    attribute; cellPos; -
    attribute; level; test016*
    attribute; maxSearchSquareDistd; -
    attribute; minimalCellsSetToVisit; -
    attribute; minNumberOfNeighbors; -
    attribute; pointsInNeighbourhood; -
    attribute; queryPoint; -
    attribute; theNearestPointIndex; -

normalMatching
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; DOUBLE_SIDED_NORMALS; -
    member; NO_NORMAL; -
    member; OPPOSITE_NORMALS; -
    member; SAME_SIDE_NORMALS; test010

Orientation
~~~~ 14 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; MINUS_BARYCENTER; -
    member; MINUS_ORIGIN; -
    member; MINUS_SENSOR_ORIGIN; -
    member; MINUS_X; -
    member; MINUS_Y; -
    member; MINUS_Z; -
    member; PLUS_BARYCENTER; -
    member; PLUS_ORIGIN; -
    member; PLUS_SENSOR_ORIGIN; -
    member; PLUS_X; -
    member; PLUS_Y; -
    member; PLUS_Z; -
    member; PREVIOUS; -
    member; UNDEFINED; -

PointCloudTpl_ccGenericPointCloud_QString
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; addPoint; test026
    method; getPoint; test011*, test016*, test026*
    method; reserve; test026*
    method; resize; -
    method; setPointSize; test051

PointDescriptor
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; point; test016
    attribute; pointIndex; test016
    attribute; squareDistd; test016

Polyline
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; isClosed; test007
    method; setClosed; test007, test021, test026, test027, test055, test063

ProgressiveCylindricalNeighbourhood
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; currentHalfLength; -
    attribute; potentialCandidates; -
    attribute; prevMaxCornerPos; -
    attribute; prevMinCornerPos; -

ProjectionType
~~~~ 6 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; INVALID_PROJECTION_TYPE; -
    member; PROJ_AVERAGE_VALUE; -
    member; PROJ_INVERSE_VAR_VALUE; -
    member; PROJ_MAXIMUM_VALUE; -
    member; PROJ_MEDIAN_VALUE; -
    member; PROJ_MINIMUM_VALUE; test023

QColor
~~~~ 87 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; alpha; test028
    method; alphaF; test028
    method; black; test028
    method; blackF; test028
    method; blue; test028
    method; blueF; test028
    method; convertTo; test028
    method; cyan; test028
    method; cyanF; test028
    method; darker; test028
    method; getCmyk; test028
    method; getCmykF; test028
    method; getHsl; test028
    method; getHslF; test028
    method; getHsv; test028
    method; getHsvF; test028
    method; getRgb; test028
    method; getRgbF; test028
    method; green; test028
    method; greenF; test028
    method; hslHue; test028
    method; hslHueF; test028
    method; hslSaturation; test028
    method; hslSaturationF; test028
    method; hsvHue; test028
    method; hsvHueF; test028
    method; hsvSaturation; test028
    method; hsvSaturationF; test028
    method; hue; test028
    method; hueF; test028
    method; isValid; test028
    method; lighter; test028
    method; lightness; test028
    method; lightnessF; test028
    method; magenta; test028
    method; magentaF; test028
    method; name; test028
    method; nameARGB; test028
    method; red; test028
    method; redF; test028
    method; rgb; test028
    method; rgba; test028
    method; rgba64; test028
    method; saturation; test028
    method; saturationF; test028
    method; setAlpha; test028
    method; setAlphaF; test028
    method; setBlue; test028
    method; setBlueF; test028
    method; setCmyk; test028
    method; setCmykF; test028
    method; setGreen; test028
    method; setGreenF; test028
    method; setHsl; test028
    method; setHslF; test028
    method; setHsv; test028
    method; setHsvF; test028
    method; setNamedColor; test028
    method; setRed; test028
    method; setRedF; test028
    method; setRgb; test028
    method; setRgba64; test028
    method; setRgbF; test028
    method; setRgbUInt; test028
    method; spec; test028
    method; toCmyk; test028
    method; toHsl; test028
    method; toHsv; test028
    method; toRgb; test028
    method; value; test028
    method; valueF; test028
    method; yellow; test028
    method; yellowF; test028
    static; colorNames; test028
    static; fromCmyk; test028
    static; fromCmykF; test028
    static; fromHsl; test028
    static; fromHslF; test028
    static; fromHsv; test028
    static; fromHsvF; test028
    static; fromRgb; test028, test029, test057
    static; fromRgba; test028
    static; fromRgba64; test028
    static; fromRgba64Q; test028
    static; fromRgbF; test028, test029
    static; fromRgbUInt; test028
    static; isValidColor; test028

QColorSpec
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; Cmyk; test028
    member; Hsl; test028
    member; Hsv; test028
    member; Invalid; -
    member; Rgb; test028

QRgba64
~~~~ 24 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; alpha; test028
    method; alpha8; -
    method; blue; test028
    method; blue8; -
    method; fromQuint64; -
    method; green; test028
    method; green8; -
    method; isOpaque; -
    method; isTransparent; -
    method; premultiplied; -
    method; red; test028
    method; red8; -
    method; setAlpha; test028
    method; setBlue; test028
    method; setGreen; test028
    method; setRed; test028
    method; toArgb32; -
    method; toQuint64; -
    method; toRgb16; -
    method; unpremultiplied; -
    static; fromArgb32; -
    static; fromRgba; test028
    static; fromRgba64; test028
    static; fromRgba64Q; test028

ReferenceCloud
~~~~ 18 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; addPointIndex; test026, test027, test055
    method; addPointIndexGlobal; -
    method; enableScalarField; test016
    method; forwardIterator; -
    method; getAssociatedCloud; test009*, test011*, test016, test019, test020*, test026*, test032*, test040*, test055*, test060*, test063*, test064*
    method; getBoundingBox; test007*, test013*, test016
    method; getCurrentPointCoordinates; test016
    method; getCurrentPointGlobalIndex; test016
    method; getCurrentPointScalarValue; test016
    method; getNextPoint; test016
    method; getPoint; test011*, test016, test026*
    method; getPointGlobalIndex; test016
    method; getPointScalarValue; -
    method; isScalarFieldEnabled; test016
    method; placeIteratorAtBeginning; test016
    method; setCurrentPointScalarValue; test016
    method; setPointScalarValue; test016
    method; size; test001*, test003*, test004*, test005*, test007*, test008*, test009*, test011*, test015*, test016, test018*, test019, test020*, test026*, test027*, test033*, test034*, test038*, test041*, test042*, test043*, test045*, test047*, test052*, test055*, test056*, test060*, test062*, test063*, test064*

ReportInfoVol
~~~~ 8 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; addedVolume; test023
    attribute; averageNeighborsPerCell; test023
    attribute; ceilNonMatchingPercent; test023
    attribute; groundNonMatchingPercent; test023
    attribute; matchingPercent; test023
    attribute; removedVolume; test023
    attribute; surface; test023
    attribute; volume; test023

RESAMPLING_CELL_METHOD
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; CELL_CENTER; test019
    member; CELL_GRAVITY_CENTER; -

ROTATION_ORDER
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; PITCH_THEN_YAW; -
    member; YAW_THEN_PITCH; -

ScalarField
~~~~ 20 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; addElement; test063
    method; computeMeanAndVariance; test002, test014, test030
    method; computeMinAndMax; test002, test049, test063
    method; currentSize; test041, test063
    method; fill; test002
    method; flagValueAsInvalid; test063
    method; fromNpArrayCopy; test002, test017, test030, test045
    method; fromNpArrayCopyFloat; test063
    method; getMax; test002, test003, test010, test014, test020, test030, test045, test049, test055
    method; getMin; test002, test010, test014, test020, test030, test045, test049
    method; getName; test001*, test002*, test003*, test007*, test009*, test011*, test014*, test018*, test035*, test038*, test041*, test060*, test063*
    method; getOffset; test002, test020
    method; getValue; test002, test063
    method; reserveSafe; test063
    method; resizeSafe; test063
    method; setName; test002*, test007*, test010*, test011*, test012*, test014*, test015*, test019*, test020*, test025*, test026*, test027*, test039*, test040*, test048*, test059*, test063*
    method; setValue; test002
    method; swap; test063
    method; toNpArrayCopy; test002*, test004*, test005*, test022*, test054*, test062*, test063*, test064*
    method; toNpArrayNoCopy; test002, test005

SFModulationParams
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; a; -
    attribute; b; -
    attribute; enabled; -

SUBSAMPLING_CELL_METHOD
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; NEAREST_POINT_TO_CELL_CENTER; test019
    member; RANDOM_POINT; test019

TRANSFORMATION_FILTERS
~~~~ 9 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; SKIP_NONE; -
    member; SKIP_ROTATION; -
    member; SKIP_RXY; -
    member; SKIP_RXZ; -
    member; SKIP_RYZ; -
    member; SKIP_TRANSLATION; -
    member; SKIP_TX; -
    member; SKIP_TY; -
    member; SKIP_TZ; -

TRIANGULATION_TYPES
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; DELAUNAY_2D_AXIS_ALIGNED; test011, test014, test015, test020, test039, test040, test055, test063
    member; DELAUNAY_2D_BEST_LS_PLANE; test011

--------------------------------
Cork
--------------------------------

6 members
(module functions)
~~~~ 1 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; initTrace_Cork; -

Cork
~~~~ 1 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    static; compute; test038*, test056

CSG_OPERATION
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; DIFF; test056*
    member; INTERSECT; test034
    member; SYM_DIFF; -
    member; UNION; -

--------------------------------
CSF
--------------------------------

2 members
(module functions)
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; computeCSF; test043
    function; initTrace_CSF; -

--------------------------------
HoughNormals
--------------------------------

2 members
(module functions)
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; computeHoughNormals; test061
    function; initTrace_HoughNormals; -

--------------------------------
HPR
--------------------------------

2 members
(module functions)
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; computeHPR; test033
    function; initTrace_HPR; -

--------------------------------
M3C2
--------------------------------

3 members
(module functions)
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; computeM3C2; test030
    function; initTrace_M3C2; -
    function; M3C2guessParamsToFile; test030

--------------------------------
MeshBoolean
--------------------------------

6 members
(module functions)
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; computeMeshBoolean; test034
    function; initTrace_MeshBoolean; -

CSG_OPERATION
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; DIFF; test056*
    member; INTERSECT; test034
    member; SYM_DIFF; -
    member; UNION; -

--------------------------------
PCL
--------------------------------

10 members
(module functions)
~~~~ 1 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; initTrace_PCL; -

FastGlobalRegistrationFilter
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; compute; test038, test056*
    method; getAutoRadius; test063
    method; getTransformation; test012*, test035*, test038
    method; setParameters; test038, test063

MLSSmoothingUpsampling
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; compute; test038, test056*
    method; getOutputCloud; test038
    method; setParameters; test038, test063*

NormalEstimation
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; compute; test038, test056*
    method; setParameters; test038, test063*

--------------------------------
PCV
--------------------------------

2 members
(module functions)
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; computeShadeVIS; test032
    function; initTrace_PCV; -

--------------------------------
PoissonRecon
--------------------------------

5 members
(module functions)
~~~~ 1 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; initTrace_PoissonRecon; -

BoundaryType
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; DIRICHLET; -
    member; FREE; -
    member; NEUMANN; -

PR
~~~~ 1 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    static; PoissonReconstruction; test053

--------------------------------
RANSAC_SD
--------------------------------

31 members
(module functions)
~~~~ 2 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; computeRANSAC_SD; test035
    function; initTrace_RANSAC_SD; -

RANSAC_PRIMITIVE_TYPES
~~~~ 5 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; RPT_CONE; test063
    member; RPT_CYLINDER; test063
    member; RPT_PLANE; test063
    member; RPT_SPHERE; test063
    member; RPT_TORUS; test063

RansacParams
~~~~ 24 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    attribute; allowFitting; -
    attribute; allowSimplification; -
    attribute; bitmapEpsilon; test035
    attribute; createCloudFromLeftOverPoints; -
    attribute; epsilon; test035
    attribute; maxConeAngle_deg; -
    attribute; maxConeLength; -
    attribute; maxConeRadius; -
    attribute; maxCylinderLength; -
    attribute; maxCylinderRadius; -
    attribute; maxNormalDev_deg; -
    attribute; maxSphereRadius; -
    attribute; maxTorusMajorRadius; -
    attribute; maxTorusMinorRadius; -
    attribute; minCylinderRadius; -
    attribute; minSphereRadius; -
    attribute; minTorusMajorRadius; -
    attribute; minTorusMinorRadius; -
    attribute; probability; -
    attribute; randomColor; -
    attribute; supportPoints; -
    method; getPrimEnabled; test063
    method; optimizeForCloud; test035, test063
    method; setPrimEnabled; test063

--------------------------------
SRA
--------------------------------

12 members
(module functions)
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    function; exportMapAsCloud; test045
    function; exportMapAsMesh; test045
    function; initTrace_SRA; -
    function; loadProfile; test045

EmptyCellFillOption
~~~~ 3 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; FILL_INTERPOLATE; -
    member; FILL_WITH_ZERO; -
    member; LEAVE_EMPTY; -

FillStrategyType
~~~~ 4 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    member; FILL_STRAT_AVG_DIST; -
    member; FILL_STRAT_MAX_DIST; -
    member; FILL_STRAT_MIN_DIST; -
    member; INVALID_STRATEGY_TYPE; -

qSRA
~~~~ 1 members

.. csv-table::
    :header: "kind";"member";"covered by tests"
    :delim: ;

    method; doComputeRadialDists; test045

