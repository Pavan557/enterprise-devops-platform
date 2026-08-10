{{- define "platform-base-library.statefulset" -}}
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: {{ include "platform-base-library.fullname" . }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "platform-base-library.labels" . | nindent 4 }}
spec:
  serviceName: {{ include "platform-base-library.fullname" . }}-headless
  replicas: {{ .Values.replicaCount | default 1 }}
  selector:
    matchLabels:
      {{- include "platform-base-library.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "platform-base-library.selectorLabels" . | nindent 8 }}
    spec:
      serviceAccountName: {{ .Values.serviceAccount.name | default (printf "k8s-sa-%s" .Release.Name) }}
      containers:
        - name: {{ .Chart.Name }}
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}"
          ports:
            - name: cluster-port
              containerPort: {{ .Values.service.clusterPort | default 7077 }}
          volumeMounts:
            - name: data-volume
              mountPath: /var/data
  volumeClaimTemplates:
    - metadata:
        name: data-volume
      spec:
        accessModes: [ "ReadWriteOnce" ]
        storageClassName: "standard-rwo"
        resources:
          requests:
            storage: {{ .Values.persistence.size | default "20Gi" }}
{{- end -}}
