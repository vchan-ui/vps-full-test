#!/bin/bash
clear

echo "========================================================"
echo "   VPS 一键终极测试（网络 / 三网 / ISP / TikTok）"
echo "========================================================"
echo

# ---------------- 基础依赖 ----------------
for i in curl wget jq dig mtr traceroute; do
  command -v $i >/dev/null 2>&1 || {
    if [ -f /etc/debian_version ]; then
      apt update -y >/dev/null 2>&1
      apt install -y $i >/dev/null 2>&1
    else
      yum install -y $i >/dev/null 2>&1
    fi
  }
done

UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/122.0"

# ---------------- IP & ASN ----------------
echo "【1】IP / ASN / ISP 属性"
echo "--------------------------------------------------------"
IP=$(curl -s https://api64.ipify.org)
INFO=$(curl -s -H "User-Agent: $UA" http://ip-api.com/json/$IP)

ASN=$(echo "$INFO" | jq -r '.as')
ISP=$(echo "$INFO" | jq -r '.isp')
COUNTRY=$(echo "$INFO" | jq -r '.country')

echo "IP      : $IP"
echo "ASN     : $ASN"
echo "ISP     : $ISP"
echo "Country : $COUNTRY"
echo

if echo "$ISP" | grep -Ei "vultr|ovh|hetzner|digitalocean|linode|oracle|alibaba|tencent"; then
  echo "🔴 ISP 判断：典型数据中心（假住宅）"
else
  echo "🟢 ISP 判断：运营商 / 类住宅"
fi
echo

# ---------------- rDNS ----------------
echo "【2】rDNS 反查"
echo "--------------------------------------------------------"
RDNS=$(dig -x $IP +short)
echo "rDNS: ${RDNS:-无 PTR}"
echo

# ---------------- 三网测速 ----------------
echo "【3】中国三网 上传 / 下载 / 延迟"
echo "--------------------------------------------------------"
curl -sL https://raw.githubusercontent.com/zhucaidan/speedtest-cn/main/speedtest-cn.sh | bash
echo

# ---------------- 回程路由 ----------------
echo "【4】三网回程路由（电信 / 联通 / 移动）"
echo "--------------------------------------------------------"
curl -sL https://raw.githubusercontent.com/zhucaidan/mtr_trace/main/mtr_trace.sh | bash
echo

# ---------------- 国际带宽 ----------------
echo "【5】国际带宽测速"
echo "--------------------------------------------------------"
bash <(curl -sL https://raw.githubusercontent.com/i-abc/Speedtest/main/speedtest.sh)
echo

# ---------------- TikTok ----------------
echo "【6】TikTok CDN 连通性（风控安全）"
echo "--------------------------------------------------------"
TT=$(curl -s -o /dev/null -w "%{http_code}" \
  -H "User-Agent: $UA" \
  https://v16-webapp.tiktok.com/)

echo "TikTok CDN HTTP Code: $TT"
[ "$TT" = "200" ] && echo "🟢 TikTok CDN 正常" || echo "🔴 TikTok 可能受限"
echo

# ---------------- Streaming ----------------
echo "【7】流媒体可访问性"
echo "--------------------------------------------------------"

check_site () {
  code=$(curl -s -o /dev/null -w "%{http_code}" -H "User-Agent: $UA" $2)
  [ "$code" = "200" ] && echo "🟢 $1 OK" || echo "🔴 $1 BLOCK ($code)"
}

check_site "Netflix" "https://www.netflix.com/"
check_site "Disney+" "https://www.disneyplus.com/"
check_site "YouTube" "https://www.youtube.com/"
echo

# ---------------- 性能（轻量） ----------------
echo "【8】CPU / 内存 / TCP 参数（轻量）"
echo "--------------------------------------------------------"
lscpu | grep -E "Model name|CPU\(s\)"
free -h
sysctl net.ipv4.tcp_congestion_control
sysctl net.ipv4.tcp_available_congestion_control
echo

echo "========================================================"
echo " ✔ 测试完成（这是实战最全稳定版）"
echo "========================================================"
echo " 建议保存整个输出，用于线路 & 节点判断"
echo
