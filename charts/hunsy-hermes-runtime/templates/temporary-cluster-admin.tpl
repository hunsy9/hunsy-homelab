{{- if .Values.rbac.temporaryClusterAdmin }}
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: hunsy-sre-temporary-snapshot-recovery-admin
  annotations:
    argocd.argoproj.io/sync-wave: "-1"
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-admin
subjects:
  - kind: ServiceAccount
    name: {{ required "temporaryClusterAdmin requires serviceAccount.name" .Values.serviceAccount.name | quote }}
    namespace: {{ required "temporaryClusterAdmin requires namespace.name" .Values.namespace.name | quote }}
{{- end }}
