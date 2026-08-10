{{- define "platform-base-library.ingress" -}}
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ include "platform-base-library.fullname" . }}
  namespace: {{ .Release.Namespace }}
  annotations:
    kubernetes.io/ingress.class: "nginx"
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
    nginx.ingress.kubernetes.io/backend-protocol: "HTTPS"
spec:
  tls:
    - hosts:
        - {{ .Values.ingress.host | default (printf "%s.ggl.cloud" .Release.Name) }}
      secretName: {{ .Values.ingress.tlsSecret | default "central-ingress-tls" }}
  rules:
    - host: {{ .Values.ingress.host | default (printf "%s.ggl.cloud" .Release.Name) }}
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: {{ include "platform-base-library.fullname" . }}
                port:
                  number: {{ .Values.service.port | default 8080 }}
{{- end -}}
