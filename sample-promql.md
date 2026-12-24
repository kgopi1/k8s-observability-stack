# List of not running pods. 
count by (pod, namespace ,)(kube_pod_status_phase{phase!="Running"} == 1)

# Process Uptime 
This Panel gives how long Application running . this is calculated by substracting current time and process_start_time. 
```
time()-avg(process_start_time_seconds{job="$job"})
```

# Total Request

Increase in http_request_total for past 5m . 
This job has multiple paths, like "/", "/metrics". So we sum all the paths.

```promql
sum(increase(http_request_total{job="python-api"}[5m]))
sum(increase(http_request_total{job="$job"}[$__range]))
sum(increase(http_request_total{job="$job",path!="/metrics"}[$__range])) # This excludes the "/metrics" endpoint
```
# Error Rate:

Error Rate in % = sum of 4.X.X errors + 5.XX errors / total number of http request. 

4.X.X - Client side errors 
5.X.X - Server side errors. 

4.x.x - sum(increase(http_request_total{job="python-api",status=~"4.."}[5m]))
5.X.x - sum(increase(http_request_total{job="python-api",status=~"5.."}[5m]))

4.x.x -> sum(increase(http_request_total{job="python-api",status=~"4.."}[5m])) or vector(0) 
5.x.x -> sum(increase(http_request_total{job="python-api",status=~"5.."}[5m])) or vector(0)

```promql
(sum(increase(http_request_total{job="$job",status=~"5.."}[$__range])) or vector(0)) + 
(sum(increase(http_request_total{job="$job",status=~"4.."}[$__range])) or vector(0)) /
(sum(increase(http_request_total{job="$job"}[$__range])))
```

# Avg Request Duration 

rate(request_duration) / rate(total_number_of_request) 

sum(rate(http_request_duration_seconds_sum)[5m]))/sum(rate(http_request_duration_seconds_count[5m]))

```promql
sum(rate(http_request_duration_seconds_sum[5m]))/sum(rate(http_request_duration_seconds_count[5m]))
```
# Time Series Charts:

## API Throughput:

```promql
rate(http_request_total{job="$job",path!="/metrics"}[$__range])
```

# Pie Chart

## Request by status

sum(rate(http_request_total[$__range])) by (status)

## Historgram . 

API Latancy:
```promql
histogram_quantile(0.05, sum(rate(http_request_duration_seconds_bucket{job="python-api", path!="/metrics"}[5m])) by (le)) # Avg Time taken by 50% of request.
```