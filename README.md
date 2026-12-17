<h1 align="center" style="color:#BFDEFF">Install dae server for linux</h1>

> [!IMPORTANT]
>
> - make sure your liunx os used systemd manager
>
> - have a socks5, http, https, ss, ssr, vmess, vless, trojan, tuic, juicity, hysteria2, etc url
>> just like the expample :
>> ```bash
>>vless://xxx
>>vmess://xxx
>>```
---

## Install
```bash
git clone https://github.com/vispce/dae.git or gh repo clone vispce/dae

cd ./dae

sudo mkdir -p /etc/dae

# Choose ONE binary for your CPU:
#   dae-linux-x86_64_v3_avx2  - requires AVX2 (newer x86_64 CPUs)
#   dae-linux-x86_64_v2_sse   - requires SSE4.2/POPCNT (older x86_64 CPUs, e.g. Intel Celeron J1900)
sudo cp ./config.dae /etc/dae/ && sudo cp ./dae-linux-x86_64_v2_sse /usr/bin/dae && sudo cp dae.service /etc/systemd/system/ && sudo cp ./geo* /etc/dae/

sudo chmod 600 /etc/dae/config.dae

sudo vim +160 /etc/dae/config.dae  ## edit your node url manually

sudo systemctl daemon-reload && sudo systemctl enable --now dae && sudo systemctl status dae --no-pager
```


## Install by shell script
```bash
git clone https://github.com/vispce/dae.git

sudo chmod +x ./dae/install_server.sh && sudo ./dae/install_server.sh
```
The script will ask you to choose the binary: `v3_avx2` for AVX2 CPUs or `v2_sse` for older CPUs.
---

> [!NOTE]
> - This document is for reference only
> - [origin dae repository](https://github.com/daeuniverse/dae "Jump to origin dae repository")
