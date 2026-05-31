# photo-scripts

A handful of shell scripts I use for photo processing. Nothing fancy.

## Scripts

- **towebp** - Batch convert images to WebP format
- **imgborder** - Add white borders and fit images to a target aspect ratio

Both scripts process files in parallel using all available CPU cores.

## Setup

```
brew bundle
make install
```

## Usage

```bash
# Convert images to webp
towebp *.jpg
towebp --remove photo.png   # delete original after conversion

# Add border (default 5%, 1:1 aspect)
imgborder photo.jpg
imgborder -b 10% -a 4:5 *.jpg
imgborder --webp -rm *.png    # output as webp + remove originals
```

## Development

```
brew bundle        # install dependencies
pre-commit install # enable pre-commit hooks
make test          # run all tests
make clean         # remove test artifacts
```
