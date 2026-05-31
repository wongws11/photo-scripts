# Common test helpers

SCRIPT_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/../.." && pwd)"
IMG2WEBP="${SCRIPT_DIR}/src/img2webp"
IMGBORDER="${SCRIPT_DIR}/src/imgborder"
FIXTURES="${SCRIPT_DIR}/tests/fixtures"

# Create a temporary working directory for each test
setup_tmpdir() {
    TEST_TMPDIR="$(mktemp -d)"
}

# Clean up temporary directory
teardown_tmpdir() {
    [[ -d "$TEST_TMPDIR" ]] && rm -rf "$TEST_TMPDIR"
}

# Copy a fixture file into the temp dir
copy_fixture() {
    cp "${FIXTURES}/$1" "${TEST_TMPDIR}/$1"
}
