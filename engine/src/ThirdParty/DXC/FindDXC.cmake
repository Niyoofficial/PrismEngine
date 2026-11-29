# FindDXC.cmake

set(DXC_SEARCH_ROOT "${CMAKE_CURRENT_LIST_DIR}")

if (DXC_ROOT)
    set(DXC_SEARCH_ROOT "${DXC_ROOT}")
endif ()

find_path(DXC_INCLUDE_DIRS
        NAMES dxc/dxcapi.h
        PATHS "${DXC_SEARCH_ROOT}/include"
        NO_DEFAULT_PATH
)

find_library(DXC_LIBRARY
        NAMES dxcompiler
        PATHS "${DXC_SEARCH_ROOT}/lib"
        NO_DEFAULT_PATH
)

find_file(DXC_DLL
        NAMES dxcompiler.dll
        PATHS
        "${DXC_SEARCH_ROOT}/bin"
        "${DXC_SEARCH_ROOT}/dll"
        NO_DEFAULT_PATH
)

find_file(DXC_DXIL_DLL
        NAMES dxil.dll
        PATHS
        "${DXC_SEARCH_ROOT}/bin"
        "${DXC_SEARCH_ROOT}/dll"
        NO_DEFAULT_PATH
)

include(FindPackageHandleStandardArgs)

find_package_handle_standard_args(DXC
        REQUIRED_VARS
        DXC_INCLUDE_DIRS
        DXC_LIBRARY
        DXC_DLL
        DXC_DXIL_DLL
)

mark_as_advanced(
        DXC_INCLUDE_DIRS
        DXC_LIBRARY
        DXC_DLL
        DXC_DXIL_DLL
)

if (DXC_FOUND AND NOT TARGET DXC)
    add_library(DXC SHARED IMPORTED GLOBAL)

    set_target_properties(DXC PROPERTIES
            IMPORTED_IMPLIB "${DXC_LIBRARY}"
            IMPORTED_LOCATION "${DXC_DLL}"

            INTERFACE_INCLUDE_DIRECTORIES "${DXC_INCLUDE_DIRS}"

            DXC_RUNTIME_DLL "${DXC_DLL}"
            DXC_DXIL_DLL "${DXC_DXIL_DLL}"
    )
endif ()
