#!/usr/bin/env bats

load "helpers"

setup() {
    setup_tmpdir
}

teardown() {
    teardown_tmpdir
}

# --- Argument parsing & help ---

@test "imgborder: shows help with -h" {
    run "$IMGBORDER" -h
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage:"* ]]
    [[ "$output" == *"--border"* ]]
    [[ "$output" == *"--aspect"* ]]
    [[ "$output" == *"--webp"* ]]
}

@test "imgborder: exits with error when no files provided" {
    run "$IMGBORDER"
    [ "$status" -eq 1 ]
    [[ "$output" == *"No input files provided"* ]]
}

@test "imgborder: rejects invalid aspect ratio" {
    run "$IMGBORDER" -a "abc:def" /tmp/fake.png
    [ "$status" -eq 1 ]
    [[ "$output" == *"Invalid aspect ratio"* ]]
}

@test "imgborder: rejects missing border argument" {
    run "$IMGBORDER" -b
    [ "$status" -eq 1 ]
    [[ "$output" == *"missing or invalid"* ]]
}

@test "imgborder: rejects missing aspect argument" {
    run "$IMGBORDER" -a
    [ "$status" -eq 1 ]
    [[ "$output" == *"missing or invalid"* ]]
}

@test "imgborder: rejects unknown option" {
    run "$IMGBORDER" --foo
    [ "$status" -eq 1 ]
    [[ "$output" == *"Unknown option"* ]]
}

@test "imgborder: skips non-existent file" {
    run "$IMGBORDER" /tmp/nonexistent_file_12345.png
    [ "$status" -eq 0 ]
    [[ "$output" == *"Skipping"* ]]
}

# --- Border & aspect ratio ---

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

@test "imgborder: preserves original by default" {
    copy_fixture "test.png"
    run "$IMGBORDER" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
}

@test "imgborder: custom aspect ratio 4:5" {
    copy_fixture "test.png"
    run "$IMGBORDER" -a 4:5 "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/test-border.png")
    w="${dims%% *}"
    h="${dims##* }"
    ratio=$(echo "scale=2; $w / $h" | bc)
    [[ "$ratio" == "0.80" || "$ratio" == ".80" ]]
}

# --- Multiple images & mixed dimensions ---

@test "imgborder: handles multiple images with different dimensions" {
    copy_fixture "test.png"
    copy_fixture "test2.jpg"
    run "$IMGBORDER" -a 1:1 "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/test2.jpg"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
    [ -f "${TEST_TMPDIR}/test2-border.jpg" ]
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
    copy_fixture "test.png"
    copy_fixture "portrait.png"
    run "$IMGBORDER" -a 1:1 "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/portrait.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
    [ -f "${TEST_TMPDIR}/portrait-border.png" ]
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
        ratio=$(echo "scale=2; $w / $h" | bc)
        [[ "$ratio" == "0.79" || "$ratio" == ".79" || "$ratio" == "0.80" || "$ratio" == ".80" || "$ratio" == "0.81" || "$ratio" == ".81" ]]
    done
}

# --- Batch & parallel ---

@test "imgborder: processes multiple files in parallel" {
    for i in 1 2 3 4 5; do
        cp "${FIXTURES}/test.png" "${TEST_TMPDIR}/img${i}.png"
    done
    run "$IMGBORDER" "${TEST_TMPDIR}"/img*.png
    [ "$status" -eq 0 ]
    for i in 1 2 3 4 5; do
        [ -f "${TEST_TMPDIR}/img${i}-border.png" ]
    done
}

@test "imgborder: --webp -rm full workflow" {
    copy_fixture "test.png"
    copy_fixture "test2.jpg"
    run "$IMGBORDER" --webp -rm "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/test2.jpg"
    [ "$status" -eq 0 ]
    [ ! -f "${TEST_TMPDIR}/test.png" ]
    [ ! -f "${TEST_TMPDIR}/test2.jpg" ]
    [ -f "${TEST_TMPDIR}/test-border.webp" ]
    [ -f "${TEST_TMPDIR}/test2-border.webp" ]
}

@test "imgborder: all options combined" {
    copy_fixture "test.png"
    run "$IMGBORDER" -b 10% -a 4:5 --webp "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.webp" ]
    dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/test-border.webp")
    w="${dims%% *}"
    h="${dims##* }"
    ratio=$(echo "scale=2; $w / $h" | bc)
    [[ "$ratio" == "0.80" || "$ratio" == ".80" ]]
}

# --- Pipeline ---

@test "imgborder then towebp pipeline" {
    copy_fixture "test.png"
    run "$IMGBORDER" -a 1:1 "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
    run "$TOWEBP" --remove "${TEST_TMPDIR}/test-border.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.webp" ]
    [ ! -f "${TEST_TMPDIR}/test-border.png" ]
}
