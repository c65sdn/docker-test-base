# Releasing

1. Every Monday, `upstream-bump.yml` looks for new stable releases of Open
   vSwitch and Mininet, and opens a pull request to update the `Dockerfile`. To
   check sooner, run that workflow by hand.
2. Select **Approve workflows to run** on the pull request. GitHub holds back
   checks on pull requests opened by a workflow until someone does.
3. `image.yml` builds the image and runs FAUCET's integration tests on it.
4. Merge the pull request. `image.yml` publishes the tested image to Docker Hub
   under the next version number and creates the GitHub release.
5. Dependabot opens a pull request in `c65sdn/faucet` to use the new version.

Any other change to `Dockerfile`, `bin` or `etc` is tested and released the same
way. An image that has not passed the tests cannot be released: test images are
kept in the GitHub container registry, and only one tagged `tested-` is copied
to Docker Hub.

GitHub turns off scheduled workflows in public repositories after 60 days
without activity. If that happens, turn `upstream-bump.yml` back on from the
Actions tab.
