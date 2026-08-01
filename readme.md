## Colima

### Install Colima

```
brew install colima
```

### Colima start
```
colima start --kubernetes --cpu 4 --memory 8
```
Learn more from [this reference](https://github.com/abiosoft/colima)

## Start sample apps
Start apps
```
kubectl label namespace default istio.io/dataplane-mode=ambient

kubectl apply -f https://raw.githubusercontent.com/istio/istio/release-1.26/samples/addons/prometheus.yaml
kubectl apply -f https://raw.githubusercontent.com/istio/istio/release-1.26/samples/addons/grafana.yaml
kubectl apply -f https://raw.githubusercontent.com/istio/istio/release-1.26/samples/addons/kiali.yaml

kubectl apply -f https://raw.githubusercontent.com/istio/istio/release-1.26/samples/bookinfo/platform/kube/bookinfo.yaml
```

Enabled `mtls` in `default` namespace
```
---
apiVersion: security.istio.io/v1beta1
kind: PeerAuthentication
metadata:
  name: peer-auth
  namespace: default
spec:
  mtls:
    mode: STRICT

```

Virtual service to use
```
---
apiVersion: networking.istio.io/v1alpha3
kind: Gateway
metadata:
  name: bookinfo-gateway
spec:
  # The selector matches the ingress gateway pod labels.
  # If you installed Istio using Helm following the standard documentation, this would be "istio=ingress"
  selector:
    istio: ingress # use istio default controller
  servers:
  - port:
      number: 8080
      name: http
      protocol: HTTP
    hosts:
      - "*"
---
apiVersion: networking.istio.io/v1alpha3
kind: VirtualService
metadata:
  name: bookinfo
spec:
  hosts:
  - "*"
  gateways:
  - bookinfo-gateway
  http:
  - match:
    - uri:
        exact: /productpage
    - uri:
        prefix: /static
    - uri:
        exact: /login
    - uri:
        exact: /logout
    - uri:
        prefix: /api/v1/products
    route:
    - destination:
        host: productpage
        port:
          number: 9080
```

Test
DNS convention:
```
http://<service-name>.<namespace>/<path>
```

Run:
```
while sleep 1; do k exec deploy/ratings-v1 -- curl -s "http://istio-ingress.istio-ingress/productpage" | grep -o "<title>.*</title>"; done
```

Port forward
```
k -n istio-ingress port-forward svc/istio-ingress 8080:80
```

## Access observability dashboards

Run these port-forwards in separate terminals:

```
kubectl --context colima -n istio-system port-forward svc/kiali 20001:20001
kubectl --context colima -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80
```

Open Kiali at `http://localhost:20001/kiali/` and Grafana at `http://localhost:3000`.

## Additional K8s Gateway CRDs
Install Kubernetes Gateway CRDs, which don’t come installed by default on most Kubernetes clusters.
Please try without this.
```
kubectl get crd gateways.gateway.networking.k8s.io &> /dev/null || \
  { kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.1.0/standard-install.yaml; }
```
