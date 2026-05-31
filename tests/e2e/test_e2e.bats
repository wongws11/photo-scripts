#!/usr/bin/env bats

load "../helpers"

setup() {
    setup_tmpdir
}

teardown() {
    teardown_tmpdir
}

# --- img2webp E2E ---

@test "e2e: img2webp converts multiple files in parallel" {
    for i in 1 2 3 4 5; do
        cp "${FIXTURES}/test.png" "${TEST_TMPDIR}/img${i}.png"
    done
    run "$IMG2WEBP" "${TEST_TMPDIR}"/img*.png
    [ "$status" -eq 0 ]
    for i in 1 2 3 4 5; do
        [ -f "${TEST_TMPDIR}/img${i}.webp" ]
    done
}

@test "e2e: img2webp handles mix of valid and invalid files" {
    copy_fixture "test.png"
    run "$IMG2WEBP" "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/nonexistent.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test.webp" ]
    [[ "$output" == *"Skipping"* ]]
    [[ "$output" == *"Success"* ]]
}

@test "e2e: img2webp --remove with multiple files" {
    for i in 1 2 3; do
        cp "${FIXTURES}/test.png" "${TEST_TMPDIR}/img${i}.png"
    done
    run "$IMG2WEBP" --remove "${TEST_TMPDIR}"/img*.png
    [ "$status" -eq 0 ]
    for i in 1 2 3; do
        [ ! -f "${TEST_TMPDIR}/img${i}.png" ]
        [ -f "${TEST_TMPDIR}/img${i}.webp" ]
    done
}

# --- imgborder E2E ---

@test "e2e: imgborder processes multiple files in parallel" {
    for i in 1 2 3 4 5; do
        cp "${FIXTURES}/test.png" "${TEST_TMPDIR}/img${i}.png"
    done
    run "$IMGBORDER" "${TEST_TMPDIR}"/img*.png
    [ "$status" -eq 0 ]
    for i in 1 2 3 4 5; do
        [ -f "${TEST_TMPDIR}/img${i}-border.png" ]
    done
}

@test "e2e: imgborder --webp -rm full workflow" {
    copy_fixture "test.png"
    copy_fixture "test2.jpg"
    run "$IMGBORDER" --webp -rm "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/test2.jpg"
    [ "$status" -eq 0 ]
    # Originals removed
    [ ! -f "${TEST_TMPDIR}/test.png" ]
    [ ! -f "${TEST_TMPDIR}/test2.jpg" ]
    # WebP outputs created
    [ -f "${TEST_TMPDIR}/test-border.webp" ]
    [ -f "${TEST_TMPDIR}/test2-border.webp" ]
}

@test "e2e: imgborder with all options combined" {
    copy_fixture "test.png"
    run "$IMGBORDER" -b 10% -a 4:5 --webp "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.webp" ]
    # Verify dimensions match 4:5 ratio
    dims=$(magick identify -format "%w %h" "${TEST_TMPDIR}/test-border.webp")
    w="${dims%% *}"
    h="${dims##* }"
    ratio=$(echo "scale=2; $w / $h" | bc)
    [[ "$ratio" == "0.80" || "$ratio" == ".80" ]]
}

# --- Pipeline E2E: imgborder then img2webp ---

@test "e2e: pipeline - imgborder then img2webp" {
    copy_fixture "test.png"
    # Step 1: add border
    run "$IMGBORDER" -a 1:1 "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.png" ]
    # Step 2: convert to webp
    run "$IMG2WEBP" --remove "${TEST_TMPDIR}/test-border.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test-border.webp" ]
    [ ! -f "${TEST_TMPDIR}/test-border.png" ]
}
