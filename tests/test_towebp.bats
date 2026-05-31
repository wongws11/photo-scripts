#!/usr/bin/env bats

load "helpers"

setup() {
    setup_tmpdir
}

teardown() {
    teardown_tmpdir
}

# --- Argument parsing & help ---

@test "towebp: shows help with -h" {
    run "$TOWEBP" -h
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage:"* ]]
    [[ "$output" == *"--remove"* ]]
}

@test "towebp: shows help with --help" {
    run "$TOWEBP" --help
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "towebp: exits with error when no files provided" {
    run "$TOWEBP"
    [ "$status" -eq 1 ]
    [[ "$output" == *"No input files provided"* ]]
}

@test "towebp: skips non-existent file" {
    run "$TOWEBP" /tmp/nonexistent_file_12345.png
    [ "$status" -eq 0 ]
    [[ "$output" == *"Skipping"* ]]
    [[ "$output" == *"File not found"* ]]
}

@test "towebp: help mentions parallel processing" {
    run "$TOWEBP" -h
    [ "$status" -eq 0 ]
    [[ "$output" == *"parallel"* ]]
}

# --- Conversion ---

@test "towebp: converts PNG to WebP" {
    copy_fixture "test.png"
    run "$TOWEBP" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Success"* ]]
    [ -f "${TEST_TMPDIR}/test.webp" ]
}

@test "towebp: converts JPG to WebP" {
    copy_fixture "test2.jpg"
    run "$TOWEBP" "${TEST_TMPDIR}/test2.jpg"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test2.webp" ]
}

@test "towebp: preserves original by default" {
    copy_fixture "test.png"
    run "$TOWEBP" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test.webp" ]
}

@test "towebp: --remove deletes original after conversion" {
    copy_fixture "test.png"
    run "$TOWEBP" --remove "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ ! -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test.webp" ]
}

@test "towebp: -rm deletes original after conversion" {
    copy_fixture "test.png"
    run "$TOWEBP" -rm "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ ! -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test.webp" ]
}

@test "towebp: output file is valid WebP" {
    copy_fixture "test.png"
    run "$TOWEBP" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    file_type=$(file -b "${TEST_TMPDIR}/test.webp")
    [[ "$file_type" == *"RIFF"* ]] || [[ "$file_type" == *"WebP"* ]]
}

# --- Batch & parallel ---

@test "towebp: converts multiple files in parallel" {
    for i in 1 2 3 4 5; do
        cp "${FIXTURES}/test.png" "${TEST_TMPDIR}/img${i}.png"
    done
    run "$TOWEBP" "${TEST_TMPDIR}"/img*.png
    [ "$status" -eq 0 ]
    for i in 1 2 3 4 5; do
        [ -f "${TEST_TMPDIR}/img${i}.webp" ]
    done
}

@test "towebp: handles mix of valid and invalid files" {
    copy_fixture "test.png"
    run "$TOWEBP" "${TEST_TMPDIR}/test.png" "${TEST_TMPDIR}/nonexistent.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test.webp" ]
    [[ "$output" == *"Skipping"* ]]
    [[ "$output" == *"Success"* ]]
}

@test "towebp: --remove with multiple files" {
    for i in 1 2 3; do
        cp "${FIXTURES}/test.png" "${TEST_TMPDIR}/img${i}.png"
    done
    run "$TOWEBP" --remove "${TEST_TMPDIR}"/img*.png
    [ "$status" -eq 0 ]
    for i in 1 2 3; do
        [ ! -f "${TEST_TMPDIR}/img${i}.png" ]
        [ -f "${TEST_TMPDIR}/img${i}.webp" ]
    done
}
