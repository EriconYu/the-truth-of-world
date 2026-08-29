# Local Web Font Fallback

Flutter Web requests a fixed fallback-font path at runtime. The WOFF2 file under `roboto/v32/` is a Basic Latin subset derived from the project's Source Han Sans CN font. Despite the engine-compatible path and filename, it is not Google Roboto and does not require a Google service.

To regenerate it with FontTools and Brotli installed:

```sh
pyftsubset assets/fonts/SourceHanSansCN-Regular.ttf \
  --output-file=web/assets/fallback_fonts/roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2 \
  --flavor=woff2 \
  --unicodes=U+0000-00FF
```

The derived font remains available under the Apache License, Version 2.0. See [`assets/fonts/LICENSE.txt`](../../../assets/fonts/LICENSE.txt) and [`THIRD_PARTY_NOTICES.md`](../../../THIRD_PARTY_NOTICES.md).
