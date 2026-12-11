# Valkey Performance Test

Spin up Valkey and Redis clusters so that we can run the performance tests and compare results.

## Usage

### Create a variables file
```bash
cp tfvars.example tester.tfvars
```

### Initialize and apply
```bash
terraform init
terraform apply -var-file tester.tfvars
```

### ssh into the testing machine

Follow the output command like
```bash
ssh -i ~/.ssh/valkey-key tester@<ip-address>
```

### Destroy
```bash
terraform destroy -var-file tester.tfvars
```

### Let's do some benchmarking
```bash
memtier_benchmark --host ${GOOGLE_REDIS_IP} --hide-histogram --cluster-mode --threads 10 --clients 50 --ratio=1:5 --pipeline=5 --test-time=120
memtier_benchmark --host ${GOOGLE_VALKEY_IP} --hide-histogram --cluster-mode --threads 10 --clients 50 --ratio=1:5 --pipeline=5 --test-time=120
```


### Let's find the max
```bash
for threads in 10 11 12 13 14 15 16; do
    for pipeline in 1 3 5 10; do
        memtier_benchmark --host ${GOOGLE_REDIS_IP} --hide-histogram --cluster-mode --threads ${threads} \
            --clients 50 --ratio=1:5 --pipeline=${pipeline} --test-time=300 --json-out-file=REDIS_${threads}_50_${pipeline}.json
        memtier_benchmark --host ${GOOGLE_VALKEY_IP} --hide-histogram --cluster-mode --threads ${threads} \
            --clients 50 --ratio=1:5 --pipeline=${pipeline} --test-time=300 --json-out-file=VALKEY9_${threads}_50_${pipeline}.json
    done
done
```


## Notes

You can disable either Redis Cluster or Memorystore Cluster by modifying the following variables `tester.tfvars` file

```
# Disable the Redis Cluster
enable_redis = false
# Disable the Valkey Cluster
enable_valkey = false
```

## Variables

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `gcp_project_id` | `string` | *(required)* | The GCP project ID to apply this config to. |
| `gcp_zone` | `string` | *(required)* | The GCP zone to apply this config to. |
| `disable_apis` | `bool` | `false` | Whether to disable enabled GCP APIs on destroy. |
| `instance_family` | `string` | `"ubuntu-2404-lts-amd64"` | GCE boot image family for the test VM. |
| `instance_project_id` | `string` | `"ubuntu-os-cloud"` | GCP project hosting the VM boot image. |
| `machine_type` | `string` | `"n2-standard-32"` | GCE machine type for the test VM. |
| `enable_redis` | `bool` | `true` | Enable or disable provisioning the Redis cluster. |
| `enable_valkey` | `bool` | `true` | Enable or disable provisioning the Valkey cluster. |
| `cluster_nodes` | `number` | `3` | Number of nodes/shards in each cluster. |
| `replica_count` | `number` | `0` | Number of replicas in each cluster. |
| `valkey_version` | `string` | `"VALKEY_9_1"` | Version of Valkey to use. |
| `valkey_mode` | `string` | `"CLUSTER"` | Valkey cluster mode (`CLUSTER` or `CLUSTER_DISABLED`). |
| `valkey_node_type` | `string` | `"STANDARD_SMALL"` | Size of Valkey nodes to use. |
| `valkey_node_transit` | `bool` | `false` | Enable or disable TLS (`SERVER_AUTHENTICATION`) for Valkey. |
| `valkey_auth_mode` | `bool` | `false` | Enable or disable token AUTH (`TOKEN_AUTH`) for Valkey. |
| `valkey_single_zone` | `bool` | `true` | Deploy Valkey in `SINGLE_ZONE` (`true`) or `MULTI_ZONE` (`false`). |
| `valkey_enable_rdb` | `bool` | `true` | Enable or disable RDB persistence for Valkey. |
| `valkey_enable_maintenance` | `bool` | `true` | Enable or disable the weekly maintenance policy for Valkey. |
