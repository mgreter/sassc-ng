cmake_minimum_required(VERSION 3.16)
project(SassC LANGUAGES C CXX)

include(GNUInstallDirs)
include(CTest)

set(SASSC_LIBSASS_SOURCE_DIR "" CACHE PATH "LibSass source directory to build alongside SassC")
if(SASSC_LIBSASS_SOURCE_DIR)
  if(NOT EXISTS "${SASSC_LIBSASS_SOURCE_DIR}/CMakeLists.txt")
    message(FATAL_ERROR "SASSC_LIBSASS_SOURCE_DIR must point to a LibSass source tree with CMake support")
  endif()
  add_subdirectory("${SASSC_LIBSASS_SOURCE_DIR}" "${CMAKE_CURRENT_BINARY_DIR}/libsass")
elseif(NOT TARGET LibSass::LibSass)
  find_package(LibSass CONFIG REQUIRED)
endif()

add_executable(sassc sassc.c)
target_link_libraries(sassc PRIVATE LibSass::LibSass)
set_target_properties(sassc PROPERTIES LINKER_LANGUAGE CXX)
if(WIN32)
  target_link_libraries(sassc PRIVATE shell32)
endif()

set(SASSC_VERSION "" CACHE STRING "SassC version reported by --version")
if(NOT SASSC_VERSION)
  find_package(Git QUIET)
  if(GIT_FOUND AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/.git")
    execute_process(COMMAND "${GIT_EXECUTABLE}" describe --abbrev=4 --dirty --always --tags
      WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
      OUTPUT_VARIABLE SASSC_GIT_VERSION OUTPUT_STRIP_TRAILING_WHITESPACE
      ERROR_QUIET RESULT_VARIABLE SASSC_GIT_RESULT)
    if(SASSC_GIT_RESULT EQUAL 0)
      set(SASSC_VERSION "${SASSC_GIT_VERSION}")
    endif()
  endif()
  if(NOT SASSC_VERSION AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/VERSION")
    file(STRINGS "${CMAKE_CURRENT_SOURCE_DIR}/VERSION" SASSC_VERSION LIMIT_COUNT 1)
  endif()
endif()
if(SASSC_VERSION)
  string(REPLACE "\\" "\\\\" _sassc_version "${SASSC_VERSION}")
  string(REPLACE "\"" "\\\"" _sassc_version "${_sassc_version}")
  target_compile_definitions(sassc PRIVATE "SASSC_VERSION=\"${_sassc_version}\"")
endif()

install(TARGETS sassc RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}")

if(BUILD_TESTING)
  find_package(Python3 REQUIRED COMPONENTS Interpreter)
  if(WIN32)
    set(_sassc_test_path "$<TARGET_FILE_DIR:LibSass::LibSass>;$ENV{PATH}")
    string(REPLACE ";" "\\;" _sassc_test_path "${_sassc_test_path}")
    add_test(NAME sassc-stdout COMMAND "${CMAKE_COMMAND}" -E env
      "PATH=${_sassc_test_path}" "${Python3_EXECUTABLE}"
      "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_stdout.py" "$<TARGET_FILE:sassc>")
  else()
    add_test(NAME sassc-stdout COMMAND "${Python3_EXECUTABLE}"
      "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_stdout.py" "$<TARGET_FILE:sassc>")
  endif()
endif()
