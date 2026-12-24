{{/*
Expand the name of the chart.
*/}}
{{- define "truenas-csi.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "truenas-csi.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "truenas-csi.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "truenas-csi.labels" -}}
helm.sh/chart: {{ include "truenas-csi.chart" . }}
{{ include "truenas-csi.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "truenas-csi.selectorLabels" -}}
app.kubernetes.io/name: {{ include "truenas-csi.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
ServiceAccount
*/}}
{{- define "truenas-csi.serviceAccountName" -}}{{ include "truenas-csi.name" . }}-controller{{ end }}

{{/*
Image reference from repository and tag. If the image already includes a tag
or digest it is used unchanged; otherwise tag or defaultTag is appended.
*/}}
{{- define "truenas-csi.image" -}}
{{- $image := .image -}}
{{- $tag := .tag | default .defaultTag -}}
{{- $last := last (splitList "/" $image) -}}
{{- if and $tag (not (contains ":" $last)) (not (contains "@" $last)) -}}
{{- $image = printf "%s:%s" $image $tag -}}
{{- end -}}
{{- $image -}}
{{- end }}

{{/*
Driver image. The tag defaults to the chart's appVersion when not set explicitly.
*/}}
{{- define "truenas-csi.driverImage" -}}
{{- include "truenas-csi.image" (dict "image" .Values.images.driver.image "tag" .Values.images.driver.tag "defaultTag" .Chart.AppVersion) -}}
{{- end }}

{{/*
Resources
*/}}
{{- define "container.resources" -}}
{{- with .resources }}
          resources:
          {{- toYaml . | nindent 12 }}
{{- end }}
{{- end -}}
