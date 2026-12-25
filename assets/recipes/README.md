# Recipe image assets

Place one distinct, properly licensed image for each recipe in this directory.

- File name: the exact recipe ID followed by `.webp` (for example, `iraqi_dolma.webp`).
- Recommended format: WebP, landscape crop, at least 1200 × 800 pixels.
- Use a photo of the actual dish; do not reuse one image for unrelated recipes.
- Record the image path in that recipe's `imageUrl` field, for example:
  `imageUrl: 'assets/recipes/iraqi_dolma.webp'`.
- Keep source/licensing notes in the project asset register before committing an image.

The UI supports local asset paths and HTTP(S) image URLs. Until a recipe receives its own verified image, it deliberately keeps the neutral artwork placeholder.
