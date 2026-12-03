# github.com/dravanet/truenas-csi-chart

## Preparations

You'll need a TrueNAS instance, it is recommended to create a dataset to hold volumes. In TrueNAS interface, create an apikey which will be used for authentication.

On nodes, where volumes will be mounted, nfs and iscsi support should be present, on debian based systems `nfs-common` and `open-iscsi` packages are needed for that.

## Quickstart

For a quick deployment, copy [local.yaml.sample](local.yaml.sample) to `local.yaml`, edit parameters in controller section:

- `default.apiurl`, `default.apikey` for api access
- `default.configurations.default.dataset`
- `default.iscsi.portal`, `default.iscsi.portalid` for iscsi based volumes (RWO)
- `default.nfs.server`, `default.nfs.allowedhosts`, `default.nfs.allowednetworks` for nfs based volumes (RWX)

Then install to a dedicated namespace:

```shell
$ kubectl create ns truenas-csi
$ helm install truenas-csi --namespace=truenas-csi -f local.yaml .
```

## Install from GHCR

Released charts are published as OCI artifacts under `ghcr.io/dravanet/truenas-csi-chart/truenas-csi`:

```shell
$ kubectl create ns truenas-csi
$ helm install truenas-csi \
    oci://ghcr.io/dravanet/truenas-csi-chart/truenas-csi \
    --version 0.4.0 --namespace=truenas-csi -f local.yaml
```

The `latest` OCI tag always points at the most recently released chart, but Helm requires an explicit
`--version` (SemVer) when installing.

If the GHCR package is private, authenticate first with a token that has `read:packages`:

```shell
$ echo "$GITHUB_TOKEN" | helm registry login ghcr.io -u <user> --password-stdin
```

## Releasing

1. Bump `version` in `Chart.yaml` following [Semantic Versioning](https://semver.org/).
2. Merge the change to `master`.

The release workflow then:

- lints the chart,
- pushes the chart to `ghcr.io/dravanet/truenas-csi-chart/truenas-csi`,
- creates the matching lightweight git tag `vX.Y.Z` if it does not exist yet,
- moves the `latest` OCI tag to the released version.

Pushing to `master` without bumping `version` does not publish a new chart; it only refreshes `latest`,
which already points at that version.
