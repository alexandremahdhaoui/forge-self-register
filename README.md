# forge-self-register

The register instance for the forge toolchain: the catalog of adoptable
versions for forge, forge-ci, forge-factory, forge-register,
forge-dev-codegen, forge-engine-kubernetes, forge-engine-container,
testenv-vm, the spec repos and the toolchain image. The pipeline is the only
writer.

Every member enters the internal track by proof. The forge-self workspace
pipeline gates on the toolchain's own test suites, mints a revision that
pins every member's sha, and the publish stage writes each member into the
internal track with that revision as provenance. A consumer running
`forge run <module> <name>` resolves the proven tuple with no version
typed.

The entries of the versions v0.45.49 to v0.72.0 name a wrong revision, and
`releases/by-tag` in forge-self-state names the right revision of each
version from v0.45.52 on.

After each release the pipeline asks the public service api.osv.dev for
known security problems of each version. The pipeline prints one line that
starts with `unmeasured` for each version that nobody checked.

Operations, run in this checkout:

```sh
forge-register status
forge-register apply
forge-ci apply --config forge-self-register/forge-ci.yaml --root ..
```
