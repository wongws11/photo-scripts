#!/usr/bin/env bats

load "../helpers"

@test "img2webp: shows help with -h" {
    run "$IMG2WEBP" -h
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage:"* ]]
    [[ "$output" == *"--remove"* ]]
}

@test "img2webp: shows help with --help" {
    run "$IMG2WEBP" --help
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "img2webp: exits with error when no files provided" {
    run "$IMG2WEBP"
    [ "$status" -eq 1 ]
    [[ "$output" == *"No input files provided"* ]]
}

@test "img2webp: skips non-existent file" {
    run "$IMG2WEBP" /tmp/nonexistent_file_12345.png
    [ "$status" -eq 0 ]
    [[ "$output" == *"Skipping"* ]]
    [[ "$output" == *"File not found"* ]]
}

@test "img2webp: help mentions parallel processing" {
    run "$IMG2WEBP" -h
    [ "$status" -eq 0 ]
    [[ "$output" == *"parallel"* ]]
}
