#!/usr/bin/env bats

load "../helpers"

setup() {
    setup_tmpdir
}

teardown() {
    teardown_tmpdir
}

@test "imgborder: adds border to PNG (default 5%, 1:1)" {
    copy_fixture "test.png"
    run "$IMGBORDER" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Created"* ]]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
}

@test "imgborder: output is square with 1:1 aspect" {
    copy_fixture "test.png"
    run "$IMGBORDER" -a 1:1 "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/test-border.png")
    w="${dims%% *}"
    h="${dims##* }"
    [ "$w" -eq "$h" ]
}

@test "imgborder: respects custom border size in pixels" {
    copy_fixture "test.png"
    run "$IMGBORDER" -b 20 -a 1:1 "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
    # Original is 100x80, with 20px border -> 140x120, then padded to 1:1 -> 140x140
    dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/test-border.png")
    w="${dims%% *}"
    h="${dims##* }"
    [ "$w" -eq "$h" ]
    [ "$w" -ge 140 ]
}

@test "imgborder: --webp outputs WebP format" {
    copy_fixture "test.png"
    run "$IMGBORDER" --webp "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.webp" ]
    [ ! -f "${TEST_TMPDIR}/test-border.png" ]
}

@test "imgborder: -rm removes original" {
    copy_fixture "test.png"
    run "$IMGBORDER" -rm "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ ! -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
}

@test "imgborder: custom aspect ratio 4:5" {
    copy_fixture "test.png"
    run "$IMGBORDER" -a 4:5 "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/test-border.png")
    w="${dims%% *}"
    h="${dims##* }"
    # Check aspect ratio: w/h should approximate 4/5 (0.8)
    ratio=$(echo "scale=2; $w / $h" | bc)
    [[ "$ratio" == "0.80" || "$ratio" == ".80" ]]
}

@test "imgborder: preserves original by default" {
    copy_fixture "test.png"
    run "$IMGBORDER" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
}
