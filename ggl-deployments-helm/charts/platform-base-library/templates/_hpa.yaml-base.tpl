{{- define "platform-base-library.hpa" -}}
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: {{ include "platform-base-library.fullname" . }}
  namespace: {{ .Release.Namespace }}
  labels:
    {{- include "platform-base-library.labels" . | nindent 4 }}
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: {{ include "platform-base-library.fullname" . }}
  minReplicas: {{ .Values.hpa.minReplicas | default 3 }}
  maxReplicas: {{ .Values.hpa.maxReplicas | default 20 }}
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: {{ .Values.hpa.targetCPUUtilization | default 75 }}
    - type: Resource
      resource:
        name: memory
        target:
          type: Utilization
          averageUtilization: {{ .Values.hpa.targetMemoryUtilization | default 80 }}
{{- end -}}
