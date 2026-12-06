# Copyright (C) 2026 Bob Rosbag <mail@bobrosbag.nl>
# SPDX-License-Identifier: GPL-3.0-or-later
#
# thunar-actions - install targets
#
#   make install          install the custom actions in $(ACTIONDIR) and
#                         the "Thunar (super user)" menu entry
#   make install-wrapper  install the thunar wrapper as $(BINDIR)/thunar
#                         (see README.md: it runs the real Thunar from
#                         $(THUNAR_REAL))
#   make uninstall        remove what install and install-wrapper installed
#   make check            sh -n on the wrapper; xmllint and
#                         desktop-file-validate when they are available
#
# Variables: PREFIX (default /usr/local), BINDIR, DATADIR, ACTIONDIR,
# APPDIR, THUNAR_REAL (default /usr/bin/thunar.real), DESTDIR (staged
# installs for packaging).

PREFIX      ?= /usr/local
BINDIR      ?= $(PREFIX)/bin
DATADIR     ?= $(PREFIX)/share
ACTIONDIR   ?= $(DATADIR)/Thunar-custom-actions
APPDIR      ?= $(DATADIR)/applications
THUNAR_REAL ?= /usr/bin/thunar.real

INSTALL ?= install

ACTIONS = $(sort $(wildcard actions/uca.d/*.xml))
DESKTOP = applications/Thunar-su.desktop

.PHONY: all install install-wrapper uninstall check

all:
	@:

install:
	$(INSTALL) -d $(DESTDIR)$(ACTIONDIR)/uca.d $(DESTDIR)$(APPDIR)
	$(INSTALL) -m 0644 actions/start.xml actions/stop.xml $(DESTDIR)$(ACTIONDIR)/
	$(INSTALL) -m 0644 $(ACTIONS) $(DESTDIR)$(ACTIONDIR)/uca.d/
	$(INSTALL) -m 0644 $(DESKTOP) $(DESTDIR)$(APPDIR)/

# Without DESTDIR, refuse to replace a thunar that is not this wrapper
# (for example Thunar itself when BINDIR is /usr/bin).
install-wrapper:
	@if [ -z "$(DESTDIR)" ] && [ -e "$(BINDIR)/thunar" ] && \
	    ! grep -q Thunar-custom-actions "$(BINDIR)/thunar"; then \
		echo "$(BINDIR)/thunar exists and is not this wrapper; not replacing it" >&2; \
		exit 1; \
	fi
	$(INSTALL) -d $(DESTDIR)$(BINDIR)
	sed -e 's|/usr/share/Thunar-custom-actions|$(ACTIONDIR)|' \
	    -e 's|/usr/bin/thunar\.real|$(THUNAR_REAL)|' thunar > thunar.tmp
	$(INSTALL) -m 0755 thunar.tmp $(DESTDIR)$(BINDIR)/thunar
	rm -f thunar.tmp

uninstall:
	rm -f $(DESTDIR)$(ACTIONDIR)/start.xml $(DESTDIR)$(ACTIONDIR)/stop.xml
	rm -f $(addprefix $(DESTDIR)$(ACTIONDIR)/uca.d/,$(notdir $(ACTIONS)))
	-rmdir $(DESTDIR)$(ACTIONDIR)/uca.d $(DESTDIR)$(ACTIONDIR)
	rm -f $(DESTDIR)$(APPDIR)/$(notdir $(DESKTOP))
	@if [ -e "$(DESTDIR)$(BINDIR)/thunar" ] && \
	    grep -q Thunar-custom-actions "$(DESTDIR)$(BINDIR)/thunar"; then \
		echo "rm -f $(DESTDIR)$(BINDIR)/thunar"; rm -f "$(DESTDIR)$(BINDIR)/thunar"; \
	fi

check:
	sh -n thunar
	@if command -v xmllint >/dev/null 2>&1; then \
		echo "xmllint: start.xml + actions + stop.xml"; \
		cat actions/start.xml $(ACTIONS) actions/stop.xml | xmllint --noout - || exit 1; \
	else \
		echo "xmllint not found, actions not checked"; \
	fi
	@if command -v desktop-file-validate >/dev/null 2>&1; then \
		echo "desktop-file-validate $(DESKTOP)"; desktop-file-validate $(DESKTOP) || exit 1; \
	else \
		echo "desktop-file-validate not found, $(DESKTOP) not checked"; \
	fi
