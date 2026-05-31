#!/usr/bin/env bats

load "../helpers"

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
