#!/usr/bin/env bash
# 搬瓦工 IP 检测：一条命令看服务器从这台电脑通不通（ping + 端口）
# 用法：bash bwg-ip-check.sh <服务器IP> [端口 ...]      不写端口就测 22
# 例子：bash bwg-ip-check.sh 1.2.3.4 22 80 443
# 只用系统自带的 ping 和 bash，不安装任何东西，不改系统设置。Linux、macOS 都能跑。

ip="$1"; shift
if [ -z "$ip" ]; then echo "用法：bash bwg-ip-check.sh <服务器IP> [端口 ...]"; exit 1; fi
ports=("$@"); [ ${#ports[@]} -eq 0 ] && ports=(22)

# ---- 1. ping 5 次 ----
if [ "$(uname)" = "Darwin" ]; then out=$(ping -c 5 -t 10 "$ip" 2>&1); else out=$(ping -c 5 -w 10 "$ip" 2>&1); fi
loss=$(echo "$out" | grep -oE '[0-9.]+% packet loss' | grep -oE '^[0-9.]+')
avg=$(echo "$out" | grep -E 'min/avg/max' | sed -E 's#.*= *[0-9.]+/([0-9.]+)/.*#\1#')
[ -z "$loss" ] && loss=100
if [ "${loss%.*}" -ge 100 ]; then ping_ok=0; ping_txt="不通（5 个包全丢）"
else ping_ok=1; ping_txt="通，丢包 ${loss}%，平均 ${avg:-?} ms"; fi

# ---- 2. 每个端口试着连一下，最多等 5 秒 ----
tcp() {  # 通返回 0
  ( exec 3<>"/dev/tcp/$1/$2" ) 2>/dev/null & local pid=$! i=0
  while kill -0 $pid 2>/dev/null; do
    i=$((i + 1)); [ $i -gt 50 ] && { kill $pid 2>/dev/null; wait $pid 2>/dev/null; return 1; }
    sleep 0.1
  done
  wait $pid
}
open=0; closed=0; lines=()
for p in "${ports[@]}"; do
  if tcp "$ip" "$p"; then open=$((open + 1)); lines+=("$(printf '端口 %-6s 通' "$p")")
  else closed=$((closed + 1)); lines+=("$(printf '端口 %-6s 不通' "$p")"); fi
done

# ---- 3. 结果和判断 ----
echo "检测对象    $ip"
echo "ping        $ping_txt"
for l in "${lines[@]}"; do echo "$l"; done
echo "----"
if [ $ping_ok -eq 1 ] && [ $closed -eq 0 ]; then
  echo "结论：从这台电脑到服务器是通的。"
  echo "下一步：这只代表你这一个网络。别的地区通不通，用多地 ping 工具再看一眼。"
elif [ $ping_ok -eq 1 ] && [ $open -eq 0 ]; then
  echo "结论：IP 是通的，端口连不上。不是 IP 被封，是端口或服务的问题。"
  echo "下一步：在 KiwiVM 网页终端里看服务有没有启动、防火墙有没有放行这个端口。"
elif [ $ping_ok -eq 1 ]; then
  echo "结论：IP 是通的，有的端口通、有的不通。不通的端口查服务和防火墙。"
elif [ $open -gt 0 ]; then
  echo "结论：ping 不通但端口能连上，服务器是正常的，只是这段网络不回应 ping。"
else
  echo "结论：从这台电脑完全连不上这个 IP。"
  echo "下一步：换一台国外的机器再跑一次。国外也不通，是服务器没开机或防火墙的问题；"
  echo "        国外通、国内各地都不通，才是 IP 在国内被封。"
fi
