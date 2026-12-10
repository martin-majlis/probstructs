# PROBSTRUCTS_ASAN controls AddressSanitizer:
#   OFF  - never use it (default)
#   ON   - always use it; the build or tests fail if the platform cannot
#   AUTO - use it only if a sanitized program builds and runs here
set(PROBSTRUCTS_ASAN OFF CACHE STRING "Use AddressSanitizer: OFF, ON or AUTO")
set_property(CACHE PROBSTRUCTS_ASAN PROPERTY STRINGS OFF ON AUTO)

if(MSVC)
    set(PROBSTRUCTS_ASAN_COMPILE_FLAGS /fsanitize=address)
    set(PROBSTRUCTS_ASAN_LINK_FLAGS /INCREMENTAL:NO)
else()
    set(PROBSTRUCTS_ASAN_COMPILE_FLAGS -fsanitize=address -fno-omit-frame-pointer)
    set(PROBSTRUCTS_ASAN_LINK_FLAGS -fsanitize=address)
endif()

set(PROBSTRUCTS_ASAN_ENABLED OFF)
if(PROBSTRUCTS_ASAN STREQUAL "AUTO")
    # Running the program matters: on some kernels (e.g. Raspberry Pi) it
    # compiles and links but the sanitizer cannot start.
    include(CheckCXXSourceRuns)
    string(REPLACE ";" " " CMAKE_REQUIRED_FLAGS "${PROBSTRUCTS_ASAN_COMPILE_FLAGS}")
    set(CMAKE_REQUIRED_LINK_OPTIONS ${PROBSTRUCTS_ASAN_LINK_FLAGS})
    check_cxx_source_runs("int main() { return 0; }" PROBSTRUCTS_ASAN_SUPPORTED)
    unset(CMAKE_REQUIRED_FLAGS)
    unset(CMAKE_REQUIRED_LINK_OPTIONS)
    if(PROBSTRUCTS_ASAN_SUPPORTED)
        set(PROBSTRUCTS_ASAN_ENABLED ON)
    endif()
elseif(PROBSTRUCTS_ASAN)
    set(PROBSTRUCTS_ASAN_ENABLED ON)
endif()

if(PROBSTRUCTS_ASAN_ENABLED)
    message(STATUS "AddressSanitizer: enabled")
    add_compile_options(${PROBSTRUCTS_ASAN_COMPILE_FLAGS})
    add_link_options(${PROBSTRUCTS_ASAN_LINK_FLAGS})
    if(MSVC)
        # /RTC1 (a Debug default) is incompatible with AddressSanitizer.
        string(REPLACE "/RTC1" "" CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG}")
    endif()
else()
    message(STATUS "AddressSanitizer: disabled")
endif()
