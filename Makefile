ifneq ($(filter 0.% 1.% 2.% 3.%,$(MAKE_VERSION)),)
$(error GNU make 4.0 or newer required)
endif
# Test delegation uses cmd by default on Windows; leave SassC's other legacy
# build recipes' shell selection unchanged.
ifneq ($(filter test test-native test-specs test-full test-probe specs,$(MAKECMDGOALS)),)
ifeq ($(OS),Windows_NT)
ifeq ($(origin SHELL),default)
SHELL := cmd.exe
endif
endif
CMD_SHELL := $(filter cmd cmd.exe CMD.EXE,$(notdir $(subst \,/,$(SHELL))))
ifneq ($(CMD_SHELL),)
ifeq ($(origin .SHELLFLAGS),default)
.SHELLFLAGS := /c
endif
endif
endif

CC       ?= cc
CXX      ?= c++
RM       ?= rm -f
CP       ?= cp -a
CHDIR    ?= chdir
MKDIR    ?= mkdir
WINDRES  ?= windres
INSTALL  ?= install
CFLAGS   ?= -Wall
CXXFLAGS ?= -Wall
LDFLAGS  ?= -Wall
ifneq "$(COVERAGE)" "yes"
  CFLAGS   += -O2
  CXXFLAGS += -O2
  LDFLAGS  += -O2
endif
ifeq "$(LIBSASS_GPO)" "generate"
  override CFLAGS   += -fprofile-generate
  override CXXFLAGS += -fprofile-generate
  override LDFLAGS  += -fprofile-generate
endif
ifeq "$(LIBSASS_GPO)" "use"
  override CFLAGS   += -fprofile-use
  override CXXFLAGS += -fprofile-use
  override LDFLAGS  += -fprofile-use
endif
override LDFLAGS  += -Wl,-undefined,error
CAT      ?= $(if $(filter $(OS),Windows_NT),type,cat)

# If you run this under windows cmd.com interpreter:
# You must provide UnxUtils rm.exe and cp.exe in path
# Otherwise certain targets may not work as intended!
# Note: It seems impossible to replace `mkdir` command

ifneq (,$(findstring /cygdrive/,$(PATH)))
	UNAME := Cygwin
	TARGET := Windows
else
ifneq (,$(findstring Windows_NT,$(OS)))
	UNAME := Windows
	TARGET := Windows
else
ifneq (,$(findstring mingw32,$(MAKE)))
	UNAME := MinGW
	TARGET := Windows
else
ifneq (,$(findstring MINGW32,$(shell uname -s)))
	UNAME := MinGW
	TARGET := Windows
else
	UNAME := $(shell uname -s)
	TARGET := $(shell uname -s)
endif
endif
endif
endif

ifeq ($(SASS_SASSC_PATH),)
	SASS_SASSC_PATH = $(abspath $(CURDIR))
endif
ifeq ($(SASS_LIBSASS_PATH),)
	SASS_LIBSASS_PATH = $(abspath $(CURDIR)/..)
endif

ifeq ($(SASSC_VERSION),)
	ifneq ($(wildcard ./.git/ ),)
		SASSC_VERSION ?= $(shell git describe --abbrev=4 --dirty --always --tags)
	endif
endif

ifeq ($(SASSC_VERSION),)
	ifneq ($(wildcard VERSION),)
		SASSC_VERSION ?= $(shell $(CAT) VERSION)
	endif
endif

ifneq ($(SASSC_VERSION),)
	override CFLAGS   += -DSASSC_VERSION="\"$(SASSC_VERSION)\""
	override CXXFLAGS += -DSASSC_VERSION="\"$(SASSC_VERSION)\""
endif

# enable mandatory flag
ifeq (Windows,$(TARGET))
	ifneq ($(BUILD),shared)
		STATIC_ALL     ?= 1
	endif
	STATIC_LIBGCC    ?= 1
	STATIC_LIBSTDCPP ?= 1
	override CXXFLAGS += -std=c++11
	override LDFLAGS  += -std=c++11
else
	STATIC_ALL       ?= 0
	STATIC_LIBGCC    ?= 0
	STATIC_LIBSTDCPP ?= 0
	override CXXFLAGS += -std=c++11
	override LDFLAGS  += -std=c++11
endif

ifneq ($(SASS_LIBSASS_PATH),)
	override CFLAGS   += -I $(SASS_LIBSASS_PATH)/include
	override CXXFLAGS += -I $(SASS_LIBSASS_PATH)/include
	# only needed to support old source tree
	# we have moved the files to src folder
	override CFLAGS   += -I $(SASS_LIBSASS_PATH)
	override CXXFLAGS += -I $(SASS_LIBSASS_PATH)
else
	# this is needed for mingw
	override CFLAGS   += -I include
	override CXXFLAGS += -I include
endif

ifneq ($(EXTRA_CFLAGS),)
	override CFLAGS   += $(EXTRA_CFLAGS)
endif
ifneq ($(EXTRA_CXXFLAGS),)
override CXXFLAGS += $(EXTRA_CXXFLAGS)
endif
ifneq ($(EXTRA_LDFLAGS),)
	override LDFLAGS  += $(EXTRA_LDFLAGS)
endif

LDLIBS = -lm

ifneq ($(BUILD),shared)
ifeq ($(UNAME),Darwin)
	LDLIBS += -lc++
else
	LDLIBS += -lstdc++
endif
endif

# link statically into lib
# makes it a lot more portable
# increases size by about 50KB
ifeq ($(STATIC_ALL),1)
	override LDFLAGS += -static
endif
ifeq ($(STATIC_LIBGCC),1)
	override LDFLAGS += -static-libgcc
endif
ifeq ($(STATIC_LIBSTDCPP),1)
	override LDFLAGS += -static-libstdc++
endif

ifeq ($(UNAME),Darwin)
	override CFLAGS += -stdlib=libc++
	override CXXFLAGS += -stdlib=libc++
	override LDFLAGS += -stdlib=libc++
endif

ifneq (Windows,$(TARGET))
	ifneq (FreeBSD,$(UNAME))
    ifneq (OpenBSD,$(UNAME))
			override LDFLAGS += -ldl
			LDLIBS += -ldl
		endif
	endif
endif

ifneq ($(BUILD),shared)
	BUILD = static
endif

ifeq (,$(PREFIX))
	ifeq (,$(TRAVIS_BUILD_DIR))
		PREFIX = /usr/local
	else
		PREFIX = $(TRAVIS_BUILD_DIR)
	endif
endif

SOURCES = sassc.c

LIB_STATIC = $(SASS_LIBSASS_PATH)/lib/libsass.a
LIB_SHARED = $(SASS_LIBSASS_PATH)/lib/libsass.so

RESOURCES =
SASSC_EXE = bin/sassc
ifeq ($(UNAME),Darwin)
	SHAREDLIB = lib/libsass.dylib
	LIB_SHARED = $(SASS_LIBSASS_PATH)/lib/libsass.dylib
endif
ifeq (Windows,$(TARGET))
	RESOURCES = libsass.res
	SASSC_EXE = bin/sassc.exe
	ifeq (shared,$(BUILD))
		override CFLAGS     += -D ADD_EXPORTS
		override CXXFLAGS   += -D ADD_EXPORTS
		LIB_SHARED  = $(SASS_LIBSASS_PATH)/lib/libsass.dll
	endif
else
ifdef WASM
	SASSC_EXE = bin/sassc.wasm
else
	override CFLAGS   += -fPIC
	override CXXFLAGS += -fPIC
	override LDFLAGS  += -fPIC
endif
endif

OBJECTS = $(SOURCES:.c=.o)
DEPFILES = $(OBJECTS:.o=.d)
SPEC_PATH = $(SASS_SPEC_PATH)
all: sassc

%.o: %.c .build-config
	$(CC) $(CFLAGS) -MMD -MP -c -o $@ $<

%.o: %.rc
	$(WINDRES) -i $< -o $@

%.o: %.cpp .build-config
	$(CXX) $(CXXFLAGS) -MMD -MP -c -o $@ $<

.build-config: FORCE
	@printf '%s\n' \
		'CC=$(CC)' 'CXX=$(CXX)' \
		'CFLAGS=$(CFLAGS)' 'CXXFLAGS=$(CXXFLAGS)' \
		'LDFLAGS=$(LDFLAGS)' 'BUILD=$(BUILD)' \
		'SASS_LIBSASS_PATH=$(SASS_LIBSASS_PATH)' > $@.tmp
	@if test -r $@ && cmp -s $@.tmp $@; then \
		$(RM) $@.tmp; \
	else \
		mv $@.tmp $@; \
	fi

FORCE:

sassc: $(SASSC_EXE)
build: build-$(BUILD)
libsass: libsass-$(BUILD)

$(SASSC_EXE): libsass build

$(DESTDIR)$(PREFIX)/:
	$(MKDIR) $(DESTDIR)$(PREFIX)

$(DESTDIR)$(PREFIX)/bin/:
	$(MKDIR) $(DESTDIR)$(PREFIX)/bin

$(DESTDIR)$(PREFIX)/bin/%: bin/%
	$(INSTALL) -v -m0755 "$<" "$@"

install: libsass-install-$(BUILD) \
	$(DESTDIR)$(PREFIX)/$(SASSC_EXE)

build-static: $(RESOURCES) $(OBJECTS) $(LIB_STATIC)
	$(CC) $(LDFLAGS) -o $(SASSC_EXE) $^ $(LDLIBS)

build-shared: $(RESOURCES) $(OBJECTS) $(LIB_SHARED)
	$(CC) $(LDFLAGS) -o $(SASSC_EXE) $(RESOURCES) $(OBJECTS) \
		-Wl,-rpath,$(DESTDIR)$(PREFIX)/lib \
		-Wl,-rpath,$(SASS_LIBSASS_PATH)/lib \
		$(LDLIBS) -L$(SASS_LIBSASS_PATH)/lib -lsass

$(LIB_STATIC): libsass-static
$(LIB_SHARED): libsass-shared

libsass-static:
ifdef SASS_LIBSASS_PATH
	$(MAKE) BUILD="static" -C $(SASS_LIBSASS_PATH)
else
	$(error SASS_LIBSASS_PATH must be defined)
endif

libsass-shared:
ifdef SASS_LIBSASS_PATH
	$(MAKE) BUILD="shared" -C $(SASS_LIBSASS_PATH)
else
	$(error SASS_LIBSASS_PATH must be defined)
endif

# nothing to do for static
libsass-install-static: libsass-static
ifdef SASS_LIBSASS_PATH
	$(MAKE) BUILD="static" -C $(SASS_LIBSASS_PATH) install
else
	$(error SASS_LIBSASS_PATH must be defined)
endif

# install shared library
libsass-install-shared: libsass-shared
ifdef SASS_LIBSASS_PATH
	$(MAKE) BUILD="shared" -C $(SASS_LIBSASS_PATH) install
else
	$(error SASS_LIBSASS_PATH must be defined)
endif

# Preserve the parent GNU make jobserver when delegating test aggregates.
test test-native test-specs test-full test-probe:
ifdef SASS_LIBSASS_PATH
	+$(MAKE) -C "$(SASS_LIBSASS_PATH)" $@ SHELL="$(SHELL)" .SHELLFLAGS="$(.SHELLFLAGS)"
else
	$(error SASS_LIBSASS_PATH must be defined)
endif

libsass.res:
	$(WINDRES) res/libsass.rc -O coff libsass.res

specs: test-specs

clean:
	rm -f $(OBJECTS) $(DEPFILES) .build-config $(SASSC_EXE) \
	      bin/*.so bin/*.dll bin/*.dylib libsass.res
ifdef SASS_LIBSASS_PATH
	$(MAKE) -C $(SASS_LIBSASS_PATH) clean
endif

.PHONY: test test-native test-specs test-full test-probe specs clean sassc \
        all build-static build-shared \
        libsass libsass-static libsass-shared
.PHONY: FORCE
.DELETE_ON_ERROR:

-include $(DEPFILES)
