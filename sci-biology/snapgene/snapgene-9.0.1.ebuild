# Copyright 1999-2020 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
inherit xdg

DESCRIPTION="Software for plasmid mapping, primer design, and restriction site analysis"
HOMEPAGE="https://www.snapgene.com/snapgene-viewer"
SRC_URI="${PN}_${PV}_linux.deb"
S="${WORKDIR}"

LICENSE="snapgene"
SLOT="0"
KEYWORDS="~amd64"

RESTRICT="bindist fetch"
QA_PREBUILT="*"

pkg_nofetch() {
	elog "Please download ${SRC_URI} from:"
	elog "${HOMEPAGE}"
	elog "and place it at your DISTDIR directory."
}

src_install() {
	dodir /
	cd "${ED}" || die
	unpack "${WORKDIR}"/data.tar.xz

	# Cleaning
	rm -rf "${ED}"/usr/share/doc/snapgene || die

	sed -i -e 's/Application;//' \
		"${ED}"/usr/share/applications/snapgene.desktop || die
	sed -i -e 's#application/x-dna;application/x-dna;##' \
		"${ED}"/usr/share/applications/snapgene.desktop || die

	# Fix invalid <weight> child elements by moving them into <glob> attributes
	# so generic extensions (e.g. *.txt, *.xml, *.rtf) do not override defaults
	# (and also fix glib:contenttype test failure)
	sed -i \
		-e '/<weight>100<\/weight>/,/<\/mime-type>/{/<glob /s|/>| weight="100"/>|;}' \
		-e '/<weight>40<\/weight>/,/<\/mime-type>/{/<glob /s|/>| weight="40"/>|;}' \
		-e '/<weight>/d' \
		"${ED}"/usr/share/mime/packages/application-x-snapgene.xml || die
}
