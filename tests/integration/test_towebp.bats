#!/usr/bin/env bats

load "../helpers"

setup() {
    setup_tmpdir
}

teardown() {
    teardown_tmpdir
}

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
    # Verify it's a valid WebP by checking file header
    file_type=$(file -b "${TEST_TMPDIR}/test.webp")
    [[ "$file_type" == *"RIFF"* ]] || [[ "$file_type" == *"WebP"* ]]
}
