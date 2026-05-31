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

@test "imgborder: handles multiple images with different dimensions" {
    # test.png is 100x80 (landscape), test2.jpg is 200x150 (landscape)
    copy_fixture "test.png"
    copy_fixture "test2.jpg"
    run "$IMGBORDER" -a 1:1 "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/test2.jpg"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
    [ -f "${TEST_TMPDIR}/test2-border.jpg" ]
    # Both outputs should be square
    dims1=$(magick identify -format "%w %h" "${TEST_TMPDIR}/test-border.png")
    w1="${dims1%% *}"; h1="${dims1##* }"
    [ "$w1" -eq "$h1" ]
    dims2=$(magick identify -format "%w %h" "${TEST_TMPDIR}/test2-border.jpg")
    w2="${dims2%% *}"; h2="${dims2##* }"
    [ "$w2" -eq "$h2" ]
}

@test "imgborder: different dimensions with 4:5 aspect ratio" {
    copy_fixture "test.png"
    copy_fixture "test2.jpg"
    run "$IMGBORDER" -a 4:5 "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/test2.jpg"
    [ "$status" -eq 0 ]
    # Verify both outputs match 4:5 ratio
    for f in test-border.png test2-border.jpg; do
        dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/${f}")
        w="${dims%% *}"; h="${dims##* }"
        ratio=$(echo "scale=2; $w / $h" | bc)
        [[ "$ratio" == "0.80" || "$ratio" == ".80" ]]
    done
}

@test "imgborder: different dimensions with 2:3 aspect ratio" {
    copy_fixture "test.png"
    copy_fixture "test2.jpg"
    run "$IMGBORDER" -a 2:3 "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/test2.jpg"
    [ "$status" -eq 0 ]
    for f in test-border.png test2-border.jpg; do
        dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/${f}")
        w="${dims%% *}"; h="${dims##* }"
        ratio=$(echo "scale=2; $w / $h" | bc)
        [[ "$ratio" == "0.66" || "$ratio" == ".66" || "$ratio" == "0.67" || "$ratio" == ".67" ]]
    done
}

@test "imgborder: mixed landscape and portrait images with 1:1 aspect" {
    # test.png is 100x80 (landscape), portrait.png is 80x120 (portrait)
    copy_fixture "test.png"
    copy_fixture "portrait.png"
    run "$IMGBORDER" -a 1:1 "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/portrait.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
    [ -f "${TEST_TMPDIR}/portrait-border.png" ]
    # Both should be square
    for f in test-border.png portrait-border.png; do
        dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/${f}")
        w="${dims%% *}"; h="${dims##* }"
        [ "$w" -eq "$h" ]
    done
}

@test "imgborder: mixed landscape and portrait images with 4:5 aspect" {
    copy_fixture "test.png"
    copy_fixture "portrait.png"
    run "$IMGBORDER" -a 4:5 "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/portrait.png"
    [ "$status" -eq 0 ]
    for f in test-border.png portrait-border.png; do
        dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/${f}")
        w="${dims%% *}"; h="${dims##* }"
        # Allow ratio to be 0.79-0.81 due to pixel rounding
        ratio=$(echo "scale=2; $w / $h" | bc)
        [[ "$ratio" == "0.79" || "$ratio" == ".79" || "$ratio" == "0.80" || "$ratio" == ".80" || "$ratio" == "0.81" || "$ratio" == ".81" ]]
    done
}

@test "imgborder: preserves original by default" {
    copy_fixture "test.png"
    run "$IMGBORDER" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
}
