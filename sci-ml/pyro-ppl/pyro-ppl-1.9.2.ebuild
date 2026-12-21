# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{13..14} )
DISTUTILS_SINGLE_IMPL=1

inherit distutils-r1

DESCRIPTION="Probabilistic programming with PyTorch"
HOMEPAGE="https://github.com/pyro-ppl/pyro"
# PyPI omits most tests, including their shared fixtures and helpers
SRC_URI="https://github.com/pyro-ppl/pyro/archive/refs/tags/${PV}.tar.gz -> ${P}.gh.tar.gz"
S="${WORKDIR}/pyro-${PV}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	sci-ml/pytorch[${PYTHON_SINGLE_USEDEP}]
	$(python_gen_cond_dep '
		dev-python/numpy[${PYTHON_USEDEP}]
		dev-python/opt-einsum[${PYTHON_USEDEP}]
		dev-python/tqdm[${PYTHON_USEDEP}]
		sci-ml/pyro-api[${PYTHON_USEDEP}]
	')
"
BDEPEND="
	test? (
		dev-build/ninja
		$(python_gen_cond_dep '
			dev-python/graphviz[${PYTHON_USEDEP}]
			dev-python/scipy[${PYTHON_USEDEP}]
		')
	)
"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_test() {
	EPYTEST_DESELECT=(
		# Takes 2h, all others take 30 min
		tests/distributions/test_stable_log_prob.py::test_stable_with_log_prob_param_fit
		# 15 GiB memory usage
		tests/ops/test_gaussian.py::test_sequential_gaussian_filter_sample_stability[1000000]
	)
	# Restore expected upstream errors
	epytest \
		-W 'error:Found vars in model but not guide:UserWarning' \
		-W 'error:Found plate statements in guide but not model:UserWarning' \
		--stage unit tests
}
