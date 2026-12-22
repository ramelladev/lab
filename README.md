# lab

The best way to learn something is to build it. This is my home lab, where I get hands-on with Kubernetes, GitOps and self-hosted infrastructure, and figure out what makes things tick. Sometimes that means breaking them first.

I'm learning in public, and this repo is the trail.

## How it's laid out

Flux handles GitOps for my clusters. My current favorite deployments are Audiobookshelf, Baby Buddy, and Mealie.

```text
kubernetes/
  apps/             app manifests: shared base plus per-cluster folders
  clusters/         Flux entry point for each cluster
  infrastructure/   controllers and their configuration
talos/              Talos patches (workdir/ is ignored by Git)
manifest-drafts/    experiments and works in progress
scripts/            helper scripts
```

## Secrets handling

Secrets in this repo are encrypted with SOPS. A few times, I pushed files that had not been encrypted. Those plaintext values are still in the Git history. I've rotated them and destroyed the cluster they belonged to. These commits along with this statement are a reminder to myself and others to always check what you're pushing.

Next up is an automated check before every commit, so this doesn't depend on me remembering to look.

I'm always up for exchanging ideas, so if you spot something I could do better, I'd like to hear it.
