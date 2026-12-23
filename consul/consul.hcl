datacenter = "devops-dc"
data_dir   = "/tmp/consul-data"
server     = true
bootstrap_expect = 1

bind_addr   = "127.0.0.1"
client_addr = "127.0.0.1"

ui_config {
  enabled = true
}
