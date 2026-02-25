# QuizMe Module Repository

Static module repository for the [QuizMe](https://github.com/AshDevFr/QuizMe-Modules) iOS app. Hosted via GitHub Pages.

## How It Works

The repository is a static site containing:

- `index.json` with metadata for all published modules
- `modules/*.zip` containing downloadable module bundles

The iOS app fetches `index.json` to populate the Browse tab, then downloads individual zip files when the user installs a module.

## Adding a New Module

1. Create a directory under `modules/` with your module name:

   ```
   modules/
     My-Module/
       module.json
       questions.json
       knowledge.json
   ```

2. Ensure all three JSON files conform to the QuizMe bundle schema. See [AUTHORING.md](AUTHORING.md) for the full schema reference.

3. Run the build script to verify your module:

   ```bash
   ./build.sh
   ```

4. Test locally:

   ```bash
   python3 -m http.server 8000 --directory dist
   ```

   Then point the iOS app at `http://localhost:8000/index.json` to verify browsing and installation work.

5. Commit and push to `main`. GitHub Actions will build and deploy automatically.

## Build Script

The `build.sh` script reads modules from `modules/`:

1. Validates each module directory has the three required JSON files
2. Validates JSON syntax with `jq`
3. Extracts metadata (id, title, description, version, etc.) from `module.json`
4. Counts questions from `questions.json` and categories from `module.json`
5. Creates flat zip archives in `dist/modules/`
6. Generates `dist/index.json` with all module entries

### Requirements

- `jq` (JSON processor)
- `zip`

Both are pre-installed on macOS and Ubuntu GitHub Actions runners.

### Environment Variables

| Variable   | Default                                       | Description                 |
| ---------- | --------------------------------------------- | --------------------------- |
| `BASE_URL` | `https://quizme-modules.github.io/repository` | Base URL for download links |

### Local Testing

```bash
# Build with local URLs
BASE_URL="http://localhost:8000" ./build.sh

# Serve locally
python3 -m http.server 8000 --directory dist
```

## Published Modules

| Module           | Questions | Description                                                                      |
| ---------------- | --------- | -------------------------------------------------------------------------------- |
| Animal Fun Facts | 100       | Fun facts about animals across mammals, birds, reptiles, ocean life, and insects |

## Deployment

Deployment is automatic via GitHub Actions on push to `main`. The workflow:

1. Runs `build.sh` to generate the `dist/` directory
2. Uploads `dist/` as a GitHub Pages artifact
3. Deploys to GitHub Pages

To deploy manually, trigger the workflow from the Actions tab using "Run workflow".
