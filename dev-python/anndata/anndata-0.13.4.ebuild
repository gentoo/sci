# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1 pypi

DESCRIPTION="Handling annotated data matrices in memory and on disk"
HOMEPAGE="
	https://anndata.readthedocs.io/
	https://github.com/scverse/anndata
"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-python/array-api-compat[${PYTHON_USEDEP}]
	dev-python/h5py[${PYTHON_USEDEP}]
	dev-python/legacy-api-wrap[${PYTHON_USEDEP}]
	dev-python/natsort[${PYTHON_USEDEP}]
	dev-python/numpy[${PYTHON_USEDEP}]
	dev-python/packaging[${PYTHON_USEDEP}]
	dev-python/pandas[${PYTHON_USEDEP}]
	dev-python/scipy[${PYTHON_USEDEP}]
	dev-python/scverse-misc[${PYTHON_USEDEP}]
	dev-python/tqdm[${PYTHON_USEDEP}]
	>=dev-python/typing-extensions-4.16[${PYTHON_USEDEP}]
	dev-python/zarr[${PYTHON_USEDEP}]
"
BDEPEND="
	dev-python/hatch-vcs[${PYTHON_USEDEP}]
	test? (
		dev-python/awkward[${PYTHON_USEDEP}]
		dev-python/boltons[${PYTHON_USEDEP}]
		dev-python/dask[${PYTHON_USEDEP}]
		dev-python/filelock[${PYTHON_USEDEP}]
		dev-python/joblib[${PYTHON_USEDEP}]
		dev-python/jsonschema[${PYTHON_USEDEP}]
		dev-python/pyarrow[${PYTHON_USEDEP}]
		dev-python/scikit-learn[${PYTHON_USEDEP}]
		dev-python/xarray[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( pytest-mock pytest-xdist )
distutils_enable_tests pytest

python_test() {
	# set parameters are in random order; this copies upstream pytest-randomly behavior
	local -x PYTHONHASHSEED=0
	local EPYTEST_DESELECT=(
		# requires dask.distributed, not in ebuild
		tests/test_dask.py::test_dask_distributed_write
		tests/test_io_elementwise.py::test_read_lazy_h5_cluster
		tests/lazy/test_concat.py::test_concat_data_with_cluster_to_memory
		# requires openpyxl
		tests/test_readwrite.py::test_read_excel
		# index arrays are read-only in pandas 3.1, already fixed in upstream dev
		tests/test_concatenate_disk.py::test_anndatas
		# pandas deprecation warnings are errors
		tests/test_backed_hdf5.py::test_read_write_X
		tests/test_base.py::test_no_uniqueness_check_gives_repeat_indices
	)

	# doctests require scanpy
	epytest -o addopts= --import-mode=importlib \
		-p testing.anndata._pytest -W ignore::anndata.ExperimentalFeatureWarning tests
}
