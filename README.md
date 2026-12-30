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

### Embedded TCSI endpoint (`tcsiaddress`)

For a NAS using the embedded TrueNAS TCSI controller, configure the single NAS
ML-DSA signing key. Only `tcsiaddress`, `privatekeyalg`, `privatekey`, and
optional `insecureSkipVerify` are copied to the rendered driver Secret.
`privatekeyalg` is one of `ml-dsa-44`, `ml-dsa-65`, or `ml-dsa-87`, and
`privatekey` is the canonical padded base64 encoding of the corresponding raw
32-byte seed (generate a matching key pair with `truenas-csi keygen`).
`configurations` still lists the StorageClasses to create, but the
configuration values are ignored and omitted because the remote middleware owns
them. Values may be objects for migration or `null`:

```yaml
controller:
  default:
    tcsiaddress: https://nas.lan:443
    privatekeyalg: ml-dsa-65
    privatekey: "<canonical-base64-32-byte-ml-dsa-seed>"
    configurations:
      default: {}
```

The legacy `apiurl` backend requires either `apikey` or `username` and
`password`. For `apiurl`, configuration entries still require `dataset` and
`deletePolicy`.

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
