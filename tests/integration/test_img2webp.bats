#!/usr/bin/env bats

load "../helpers"

setup() {
    setup_tmpdir
}

teardown() {
    teardown_tmpdir
}

@test "img2webp: converts PNG to WebP" {
    copy_fixture "test.png"
    run "$IMG2WEBP" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Success"* ]]
    [ -f "${TEST_TMPDIR}/test.webp" ]
}

@test "img2webp: converts JPG to WebP" {
    copy_fixture "test2.jpg"
    run "$IMG2WEBP" "${TEST_TMPDIR}/test2.jpg"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test2.webp" ]
}

@test "img2webp: preserves original by default" {
    copy_fixture "test.png"
    run "$IMG2WEBP" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test.webp" ]
}

@test "img2webp: --remove deletes original after conversion" {
    copy_fixture "test.png"
    run "$IMG2WEBP" --remove "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ ! -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test.webp" ]
}

@test "img2webp: -rm deletes original after conversion" {
    copy_fixture "test.png"
    run "$IMG2WEBP" -rm "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    [ ! -f "${TEST_TMPDIR}/test.png" ]
    [ -f "${TEST_TMPDIR}/test.webp" ]
}

@test "img2webp: output file is valid WebP" {
    copy_fixture "test.png"
    run "$IMG2WEBP" "${TEST_TMPDIR}/test.png"
    [ "$status" -eq 0 ]
    # Verify it's a valid WebP by checking file header
    file_type=$(file -b "${TEST_TMPDIR}/test.webp")
    [[ "$file_type" == *"RIFF"* ]] || [[ "$file_type" == *"WebP"* ]]
}
