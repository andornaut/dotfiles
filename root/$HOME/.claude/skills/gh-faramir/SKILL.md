---
name: gh-faramir
description: Pass the brokered GitHub token to gh through Faramir. Use for GitHub CLI or gh api reads that need the brokered credential, and for checking or hitting GitHub rate limits.
---

# gh through Faramir

When authorized to use the brokered GitHub credential for public-repository reads,
pass its reference to `gh` through Faramir:

```sh
faramir run --env GH_TOKEN=faramir://github_token -- \
  gh api --hostname github.com --method GET user --jq .login
faramir run --env GH_TOKEN=faramir://github_token -- \
  gh api --hostname github.com --method GET rate_limit --jq '.resources.core'
```

The first command checks the authenticated login. The second reports the REST core
quota and reset time without spending quota. All credentials for the same account
share the primary quota; if it is exhausted, wait until reset. Private repositories
and protected settings may need separately authorized access.

[GitHub REST rate limits](https://docs.github.com/en/rest/rate-limit/rate-limit)
