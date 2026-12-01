{{- if .Values.rbac.ghcrRecovery.enabled }}
{{- $saName := required "ghcrRecovery serviceAccount.name required" .Values.rbac.ghcrRecovery.serviceAccount.name }}
{{- $saNamespace := required "ghcrRecovery serviceAccount.namespace required" .Values.rbac.ghcrRecovery.serviceAccount.namespace }}
{{- range $grant := list (dict "namespace" "hunsy-bot" "verbs" (list "get")) (dict "namespace" "hunsy-asset-platform" "verbs" (list "get" "update")) }}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: hunsy-sre-temporary-ghcr-recovery
  namespace: {{ $grant.namespace | quote }}
  annotations:
    argocd.argoproj.io/sync-wave: "-1"
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    resourceNames: ["ghcr-pull-secret"]
    verbs: {{ toJson $grant.verbs }}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: hunsy-sre-temporary-ghcr-recovery
  namespace: {{ $grant.namespace | quote }}
  annotations:
    argocd.argoproj.io/sync-wave: "-1"
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: hunsy-sre-temporary-ghcr-recovery
subjects:
  - kind: ServiceAccount
    name: {{ $saName | quote }}
    namespace: {{ $saNamespace | quote }}
{{- end }}
{{- end }}
