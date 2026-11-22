---
title: Publications
cms_exclude: true

# No standalone page per publication: titles link straight to the paper (DOI/arXiv).
# Resources such as cite.bib are still published so the CITE buttons keep working.
cascade:
  - target:
      kind: page
    build:
      render: never
      list: always
      publishResources: true

# View.
view: citation

# Optional header image (relative to `static/media/` folder).
banner:
  caption: ''
  image: ''
---
