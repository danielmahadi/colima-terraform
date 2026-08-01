resource "helm_release" "kiali" {
  chart      = "kiali-server"
  name       = "kiali"
  namespace  = kubernetes_namespace_v1.istio_system.metadata[0].name
  repository = var.kiali_chart_url
  version    = var.kiali_version

  set {
    name  = "auth.strategy"
    value = "anonymous"
  }

  set {
    name  = "external_services.prometheus.url"
    value = "http://kube-prometheus-stack-prometheus.monitoring.svc:9090"
  }

  set {
    name  = "external_services.grafana.enabled"
    value = "true"
  }

  set {
    name  = "external_services.grafana.internal_url"
    value = "http://kube-prometheus-stack-grafana.monitoring.svc:80"
  }

  set {
    name  = "external_services.grafana.external_url"
    value = "http://localhost:3000"
  }

  depends_on = [
    helm_release.kube-prometheus-stack,
  ]
}
