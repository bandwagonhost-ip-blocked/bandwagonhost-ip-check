# 搬瓦工IP检测脚本：一条命令测 ping 和端口，判断服务器通不通

搬瓦工（BandwagonHost）的服务器连不上，先分清是哪一种：IP 不通、端口不通，还是自己的网络有问题。这个脚本对一个 IP 做 5 次 ping，再逐个试你给的端口，最后直接告诉你结论和下一步。还没买、想要换 IP 方便的套餐，看 [40G CN2 GIA-E](https://www.bwg-cn88.com/9.html?f=gh-ip)（$89.99/季，多个机房可免费迁移）。

- 只用系统自带的 `ping` 和 `bash`，不安装任何东西，不改系统设置
- Linux、macOS 直接跑；Windows 用 WSL
- 不写端口就测 22（SSH）

## 怎么用

```bash
git clone https://github.com/bandwagonhost-ip-blocked/bandwagonhost-ip-check.git
cd bandwagonhost-ip-check
bash bwg-ip-check.sh 你的服务器IP              # 测 ping 和 22 端口
bash bwg-ip-check.sh 你的服务器IP 22 80 443    # 多测几个端口
```

要判断 IP 是不是在国内被封，在国内的电脑上跑一次，再找一台国外的机器跑一次，对照下面的表。

## 结果怎么看

<table>
<thead>
<tr><th width="157" align="center">国内跑的结果</th><th width="157" align="center">国外跑的结果</th><th width="357" align="left">说明什么</th><th width="441" align="left">下一步</th></tr>
</thead>
<tbody>
<tr><td align="center">完全不通</td><td align="center">完全不通</td><td align="left">服务器没开机，或防火墙把自己挡住了</td><td align="left">在 KiwiVM 面板确认 Running，再查防火墙规则</td></tr>
<tr><td align="center">完全不通</td><td align="center">通</td><td align="left">IP 在国内被封</td><td align="left">付费换 IP，或者等解除后免费迁移机房</td></tr>
<tr><td align="center">IP 通，端口不通</td><td align="center">IP 通，端口不通</td><td align="left">端口或服务的问题</td><td align="left">查服务有没有启动、防火墙有没有放行</td></tr>
<tr><td align="center">通</td><td align="center">通</td><td align="left">服务器正常</td><td align="left">问题在自己的网络或客户端设置</td></tr>
</tbody>
</table>

## 真实输出

下面三段是云服务器上的测试结果，原文在 [`examples/`](examples/) 里。

全通：

```text
$ bash bwg-ip-check.sh 74.82.195.144
检测对象    74.82.195.144
ping        通，丢包 0%，平均 36.787 ms
端口 22     通
----
结论：从这台电脑到服务器是通的。
下一步：这只代表你这一个网络。别的地区通不通，用多地 ping 工具再看一眼。
```

IP 通，有的端口不通：

```text
$ bash bwg-ip-check.sh 162.244.241.102 22 80 443
检测对象    162.244.241.102
ping        通，丢包 0%，平均 137.599 ms
端口 22     不通
端口 80     通
端口 443    通
----
结论：IP 是通的，有的端口通、有的不通。不通的端口查服务和防火墙。
```

完全不通（`192.0.2.1` 是文档用的保留地址，从哪里都不通，这里用它演示）：

```text
$ bash bwg-ip-check.sh 192.0.2.1 22
检测对象    192.0.2.1
ping        不通（5 个包全丢）
端口 22     不通
----
结论：从这台电脑完全连不上这个 IP。
下一步：换一台国外的机器再跑一次。国外也不通，是服务器没开机或防火墙的问题；
        国外通、国内各地都不通，才是 IP 在国内被封。
```

## 确认 IP 被封以后

<table>
<thead>
<tr><th width="245" align="left">办法</th><th width="270" align="center">费用</th><th width="459" align="left">前提</th></tr>
</thead>
<tbody>
<tr><td align="left">付费换 IP</td><td align="center">7.39 美元一次</td><td align="left">没有前提，被封期间也能申请</td></tr>
<tr><td align="left">迁移机房</td><td align="center">免费</td><td align="left">IP 要连续 7 天不在封锁名单上</td></tr>
<tr><td align="left">SLA 套餐免费换</td><td align="center">免费，每两周一次</td><td align="left">只限 ECOMMERCE SLA 套餐</td></tr>
</tbody>
</table>

付费换 IP 每一步的截图见 [搬瓦工换 IP 教程](https://www.bwhguide.com/tutorials/change-ip/)。

## 在售套餐

<!-- 推荐套餐三张卡：由 businesses/bwg/github/cards.py 生成，改内容改 cards.json -->
<table>
<thead>
<tr><th width="400" align="center">最在意 IP，要能直接换</th><th width="400" align="center">建站、长期用 · 推荐</th><th width="400" align="center">只是练手</th></tr>
</thead>
<tbody>
<tr><td align="center">40G ECOMMERCE SLA</td><td align="center"><b>40G CN2 GIA-E</b></td><td align="center">40G KVM PROMO</td></tr>
<tr><td align="center">$116.99&nbsp;/&nbsp;季</td><td align="center"><b>$89.99&nbsp;/&nbsp;季</b></td><td align="center">$52.99&nbsp;/&nbsp;半年</td></tr>
<tr><td align="center">2 GB 内存 · 40 GB 硬盘</td><td align="center">2 GB 内存 · 40 GB 硬盘</td><td align="center">2 GB 内存 · 40 GB 硬盘</td></tr>
<tr><td align="center">每两周可免费换一次 IP</td><td align="center">多个机房可免费迁移</td><td align="center">多个机房可免费迁移</td></tr>
<tr><td align="center">洛杉矶，独享核心</td><td align="center">迁移一次换一个新 IP</td><td align="center">折合每月不到 9 美元</td></tr>
<tr><td align="center"><a href="https://www.bwg-cn88.com/60.html?f=gh-ip">查看购买页</a></td><td align="center"><a href="https://www.bwg-cn88.com/9.html?f=gh-ip">查看购买页</a></td><td align="center"><a href="https://www.bwg-cn88.com/24.html?f=gh-ip">查看购买页</a></td></tr>
</tbody>
</table>

价格和库存以购买页为准。要更大的配置，看[全部在售方案](https://www.bwg-cn88.com/all.html?f=gh-ip)。

## 许可

脚本按 [MIT](LICENSE) 许可发布，可以自由使用和修改。
