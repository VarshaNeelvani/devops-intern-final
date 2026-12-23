datacenter = "devops-dc"
data_dir   = "/tmp/nomad-data"
bind_addr = "0.0.0.0"

advertise {
  http = "172.19.166.41"
  rpc  = "172.19.166.41"
  serf = "172.19.166.41"
}

server {
  enabled          = true
  bootstrap_expect = 1
}

client {
  enabled = true
}

consul {
  address          = "127.0.0.1:8500"
  auto_advertise   = true
  server_auto_join = true
  client_auto_join = true
}
