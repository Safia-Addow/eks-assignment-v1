{{/*
Expand the name of the chart.
*/}}
{{- define "eks-assignment-app.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "eks-assignment-app.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- include "eks-assignment-app.name" . }}
{{- end }}
{{- end }}

{{/*
Common labels.
*/}}
{{- define "eks-assignment-app.labels" -}}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
app.kubernetes.io/name: {{ include "eks-assignment-app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels.
*/}}
{{- define "eks-assignment-app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "eks-assignment-app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}