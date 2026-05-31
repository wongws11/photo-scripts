#!/usr/bin/env bats

load "../helpers"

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
