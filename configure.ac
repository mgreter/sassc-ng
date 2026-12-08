#                                               -*- Autoconf -*-
# Process this file with autoconf to produce a configure script.

AC_PREREQ([2.61])

AC_INIT([sassc], m4_esyscmd_s([./version.sh]), [support@moovweb.com])
AC_CONFIG_SRCDIR([sassc.c])
AC_CONFIG_MACRO_DIR([m4])
AC_CONFIG_HEADERS([config.h])
AC_CONFIG_FILES([sassc_version.h])
AC_CONFIG_AUX_DIR([script])
# These are flags passed to automake
# Though they look like gcc flags!
AM_INIT_AUTOMAKE([foreign parallel-tests -Wall])
m4_ifdef([AM_SILENT_RULES], [AM_SILENT_RULES([no])])

# the new prefered way
# only need install path
AC_ARG_WITH([libsass],
  [AS_HELP_STRING([--with-libsass],
    [libsass install location])],
  [LDFLAGS="$LDFLAGS -L$withval/lib"]
  [CPPFLAGS="$CPPFLAGS -I$withval/include"])

# this is discouraged, use `with-libsass`:
AC_ARG_WITH([libsass-lib],
  [AS_HELP_STRING([--with-libsass-lib],
    [location of libsass library])],
  [AC_MSG_WARN([use of --with-libsass-lib is discouraged!
  use new syntax: ./configure --with-libsass="prefix"])]
  [LDFLAGS="$LDFLAGS -L$withval"])

# this is discouraged, use `with-libsass`:
# ./configure INCLUDE_PATH="build/include"
AC_ARG_WITH([libsass-include],
  [AS_HELP_STRING([--with-libsass-include],
    [location of libsass headers])],
  [AC_MSG_WARN([use of --with-libsass-include is discouraged,
  use new syntax: ./configure --with-libsass="prefix"])]
  [CPPFLAGS="$CPPFLAGS -I$withval"])

# Checks for programs.
AC_USE_SYSTEM_EXTENSIONS
AC_PROG_CC
AC_PROG_CXX
AC_LANG([C++])
# Check fails on Travis, but it works fine
# AX_CXX_COMPILE_STDCXX_11([ext],[optional])
AC_CHECK_TOOL([AR], [ar], [false])
AC_CHECK_TOOL([DLLTOOL], [dlltool], [false])
AC_CHECK_TOOL([DLLWRAP], [dllwrap], [false])
AC_CHECK_TOOL([WINDRES], [windres], [false])
m4_ifdef([AM_PROG_AR], [AM_PROG_AR])
LT_INIT([dlopen])

AS_CASE([$host], [*-*-mingw*], [is_mingw32=yes], [is_mingw32=no])
AM_CONDITIONAL(COMPILER_IS_MINGW32, test "x$is_mingw32" = "xyes")

dnl The dlopen() function is in the C library for *BSD and in
dnl libdl on GLIBC-based systems
if test "x$is_mingw32" != "xyes"; then
  AC_SEARCH_LIBS([dlopen], [dl dld], [], [
    AC_MSG_ERROR([unable to find the dlopen() function])
  ])
else
  LIBS="-lshell32 $LIBS"
fi

# Query private dependencies as well: the selected installation may contain
# only a static archive. Do not accidentally use metadata from another prefix.
AC_ARG_VAR([PKG_CONFIG], [path to pkg-config (set to false to disable)])
AS_IF([test -z "$PKG_CONFIG"], [AC_PATH_TOOL([PKG_CONFIG], [pkg-config], [false])])
sassc_pc=libsass
AS_IF([test -n "$with_libsass_lib"], [sassc_pc="$with_libsass_lib/pkgconfig/libsass.pc"])
AS_IF([test -n "$with_libsass"], [sassc_pc="$with_libsass/lib/pkgconfig/libsass.pc"])
AS_IF([$PKG_CONFIG --exists "$sassc_pc"], [
  sassc_deps=`$PKG_CONFIG --static --libs "$sassc_pc"` || AC_MSG_ERROR([unable to query libsass dependencies])
  sassc_cflags=`$PKG_CONFIG --cflags "$sassc_pc"` || AC_MSG_ERROR([unable to query libsass compiler flags])
  CPPFLAGS="$CPPFLAGS $sassc_cflags"
  LIBS="$sassc_deps $LIBS"
])

# SassC uses the current umbrella header and links with the C++ driver.
AC_CHECK_LIB([sass],[libsass_version],, [AC_MSG_ERROR([unable to find libsass library (use --with-libsass?)])])
AC_CHECK_HEADERS([sass.h],, [AC_MSG_ERROR([unable to find libsass headers (use --with-libsass?)])])

# Checking libsass_version alone doesn't pull the compiler (and its thread
# dependencies) from a static archive. Probe a real compile, without running it.
AC_MSG_CHECKING([whether the LibSass compiler links])
sassc_save_LIBS=$LIBS
sassc_linked=no
for sassc_threads in none -pthread -lpthread; do
  LIBS=$sassc_save_LIBS
  AS_IF([test "x$sassc_threads" != xnone], [LIBS="$LIBS $sassc_threads"])
  AC_LINK_IFELSE([AC_LANG_PROGRAM([[#include <sass.h>]], [[
    struct SassCompiler* compiler = sass_make_compiler();
    int status = sass_compiler_execute(compiler);
    sass_delete_compiler(compiler);
    return status;
  ]])], [sassc_linked=yes; break])
done
AC_MSG_RESULT([$sassc_linked])
AS_IF([test "x$sassc_linked" != xyes], [
  AC_MSG_ERROR([unable to link a LibSass compiler; install pkg-config and libsass.pc or supply static dependencies in LIBS])
])

AC_ARG_ENABLE([coverage],
  [AS_HELP_STRING([--enable-coverage],
    [enable coverage report for test suite])],
    [enable_cov=$enableval],
    [enable_cov=no])

if test "x$enable_cov" = "xyes"; then

    AC_CHECK_PROG(GCOV, gcov, gcov)

    # Remove all optimization flags from C[XX]FLAGS
    changequote({,})
    CFLAGS=`echo "$CFLAGS" | $SED -e 's/-O[0-9]*//g'`
    CXXFLAGS=`echo "$CXXFLAGS" | $SED -e 's/-O[0-9]*//g'`
    changequote([,])

    AC_SUBST(GCOV)
fi

AC_CHECK_PROG(WINDRES, windres, windres)

AM_CONDITIONAL(ENABLE_COVERAGE, test "x$enable_cov" = "xyes")

AC_MSG_NOTICE([Building sassc ($VERSION)])

AC_CONFIG_FILES([GNUmakefile])
AC_OUTPUT
