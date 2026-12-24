## Host Discovery

- most effective is ICMP echo requests

**Scan Network Range**

```sh
sudo nmap 10.129.2.0/24 -sn -oA tnet | grep for | cut -d" " -f5
10.129.2.4
10.129.2.10
10.129.2.11
10.129.2.18
10.129.2.19
10.129.2.20
10.129.2.28
```

- `10.129.2.0/24` is the target network range (subnet)  
- `-sn` disables port scanning  
- `-oA tnet` stores results in all formats, file starts with name tnet  
- only works if firewall of these hosts allow, otherwise we need to evade IDS/Firewall via other techniques

**Scanning list of IPs**

- we may be given a list of IPs during internal pentest  
- we can work with lists using nmap

```sh
cat hosts.lst

10.129.2.4
10.129.2.10
10.129.2.11
10.129.2.18
10.129.2.19
10.129.2.20
10.129.2.28

sudo nmap -sn -oA tnet -iL hosts.lst | grep for | cut -d" " -f5

10.129.2.18
10.129.2.19
10.129.2.20
```

- `-sn` disables port scanning  
- `-iL` performs scans against the targets provided in `hosts.lst`  
- only 3 of 7 hosts are active

**Scanning Multiple IPs**

- we can scan multiple IPs without a list

```sh
sudo nmap -sn -oA tnet 10.129.2.18 10.129.2.19 10.129.2.20| grep for | cut -d" " -f5

10.129.2.18
10.129.2.19
10.129.2.20

# or define range in respective octet
sudo nmap -sn -oA tnet 10.129.2.18-20| grep for | cut -d" " -f5

10.129.2.18
10.129.2.19
10.129.2.20
```

**Packet Trace**

- disabling port scan with `-sn` causes nmap to automatically ping scan with ICMP Echo Requests `-PE`, responses are ICMP reply if host is alive  
- to ensure ICMP echo requests are sent, we can define `-PE`

```sh
sudo nmap 10.129.2.18 -sn -oA host -PE --packet-trace 

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-15 00:08 CEST
SENT (0.0074s) ARP who-has 10.129.2.18 tell 10.10.14.2
RCVD (0.0309s) ARP reply 10.129.2.18 is-at DE:AD:00:00:BE:EF
Nmap scan report for 10.129.2.18
Host is up (0.023s latency).
MAC Address: DE:AD:00:00:BE:EF
Nmap done: 1 IP address (1 host up) scanned in 0.05 seconds
```

- `-PE` performs ping scan by using ICMP echo requests against target  
- `--packet-trace` shows all packets sent and received

**Reason Option**

- an alternate way to see why nmap marked the target as "alive"

```sh
sudo nmap 10.129.2.18 -sn -oA host -PE --reason 

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-15 00:10 CEST
SENT (0.0074s) ARP who-has 10.129.2.18 tell 10.10.14.2
RCVD (0.0309s) ARP reply 10.129.2.18 is-at DE:AD:00:00:BE:EF
Nmap scan report for 10.129.2.18
Host is up, received arp-response (0.028s latency).
MAC Address: DE:AD:00:00:BE:EF
Nmap done: 1 IP address (1 host up) scanned in 0.03 seconds
```

- `--reason` displays reason for specific result, seen here: `Host is up, received arp-response (0.028s latency).`

**Disable ARP Requests**

- nmap detects if host is alive primarily through arp request/reply alone, thus we can disable and use ICMP only

```sh
sudo nmap 10.129.2.18 -sn -oA host -PE --packet-trace --disable-arp-ping 

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-15 00:12 CEST
SENT (0.0107s) ICMP [10.10.14.2 > 10.129.2.18 Echo request (type=8/code=0) id=13607 seq=0] IP [ttl=255 id=23541 iplen=28 ]
RCVD (0.0152s) ICMP [10.129.2.18 > 10.10.14.2 Echo reply (type=0/code=0) id=13607 seq=0] IP [ttl=128 id=40622 iplen=28 ]
Nmap scan report for 10.129.2.18
Host is up (0.086s latency).
MAC Address: DE:AD:00:00:BE:EF
Nmap done: 1 IP address (1 host up) scanned in 0.11 seconds
```

- `--disable-arp-ping` disables the arp ping to fallback to ICMP only

**Practice Questions**

**Based on the last result, find out which operating system it belongs to. Submit the name of the operating system as result.**

- Answer: Windows  
- Reasoning: We can get the answer by looking at the TTL information. TTL is able to give us insight as to what OS the host is, differing TTL values indicate different OS. Windows has a ttl=128.

## Host and Port Scanning

After we determine a host is alive, we need to get a better view of the system:

- Open ports and services  
- Service versions  
- Information that these services provide  
- Operating System

**States of Scanned Port**

| State | Description |
| :---- | :---- |
| open | Tells us that the connection to the scanned port has been **established**. These connections can either be TCP connections, UDP datagrams, or SCTP associations. |
| closed | When it's shown as closed, the TCP protocol indicates that the packet we received back contains an **RST** flag. This method can be used to determine if the target is alive or not as well. |
| filtered | nmap cannot correctly identify if the scanned port is open or closed; either no response is returned from the target for the port OR we get an error code from the target. |
| unfiltered | This state of a port only occurs during the TCP-ACK scan, this means that the port is accessible but we cannot determine if it is open or closed. |
| open\|filtered | This happens if we do not get a response for a specific port. This indicates that a firewall or packet filter may protect the port. |
| closed\|filtered | This only occurs in the IP ID idle scans and indicates that it was impossible to determine if the scanned port is closed or filtered by a firewall. |

## Discovering Open TCP Ports

Nmap by default scans the top 1000 TCP ports with the SYN scan (`-sS`). SYN scan is the stealthy, half-open scan which requires root; this is because we need socket perms to create raw TCP packets. Otherwise, it is `-sT`.

**Scanning Top 10 TCP Ports**

```sh
sudo nmap 10.129.2.28 --top-ports=10 

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-15 15:36 CEST
Nmap scan report for 10.129.2.28
Host is up (0.021s latency).

PORT     STATE    SERVICE
21/tcp   closed   ftp
22/tcp   open     ssh
23/tcp   closed   telnet
25/tcp   open     smtp
80/tcp   open     http
110/tcp  open     pop3
139/tcp  filtered netbios-ssn
443/tcp  closed   https
445/tcp  filtered microsoft-ds
3389/tcp closed   ms-wbt-server
MAC Address: DE:AD:00:00:BE:EF (Intel Corporate)

Nmap done: 1 IP address (1 host up) scanned in 1.44 seconds
```

- `--top-ports=10` scans specified top ports that are defined as most frequent

**Tracing Packets**

```sh
sudo nmap 10.129.2.28 -p 21 --packet-trace -n -Pn --disable-arp-ping
```

- `--packet-trace` shows all packets sent and received  
- `-n` disables DNS resolution  
- `--disable-arp-ping` disables ARP ping  
- SENT: TCP packet with SYN flag  
- RCVD: target responds with TCP RA (RST and ACK), which is used to acknowledge receipt of the TCP packet (ACK) and to end the TCP session (RST)

**TCP Connect Scan**

- `-sT`; uses the TCP three-way handshake to determine if port is open or closed  
- SYN \-\> SYN-ACK \-\> RST  
- highly accurate, but not stealthy as it fully establishes a connection with the target and creates logs on most systems; easily detected by IDS/IPS

```sh
sudo nmap 10.129.2.28 -p 443 -sT --packet-trace --disable-arp-ping -Pn -n --reason
```

**Filtered Ports**

- several reasons for being filtered; most cases due to firewalls having certain rules set to handle specific connections  
- nmap receives no response from our target and retry rate (`--max-retries` \= 10\)

If we know for a fact the host is alive, we can deduce that firewall on this port is rejecting the packets, take a look at the port later:

```sh
sudo nmap 10.129.2.28 -p 445 --packet-trace -n --disable-arp-ping -Pn

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-15 15:55 CEST
SENT (0.0388s) TCP 10.129.2.28:52472 > 10.129.2.28:445 S ttl=49 id=21763 iplen=44  seq=1418633433 win=1024 <mss 1460>
RCVD (0.0487s) ICMP [10.129.2.28 > 10.129.2.28 Port 445 unreachable (type=3/code=3) ] IP [ttl=64 id=20998 iplen=72 ]
Nmap scan report for 10.129.2.28
Host is up (0.0099s latency).

PORT    STATE    SERVICE
445/tcp filtered microsoft-ds
MAC Address: DE:AD:00:00:BE:EF (Intel Corporate)

Nmap done: 1 IP address (1 host up) scanned in 0.05 seconds
```

- See ICMP reply type=3 and error code=3

## Discovering Open UDP Ports

UDP is a stateless protocol; UDP scan `-sU` is much slower than TCP scan `-sS`

**UDP Port Scan**

```sh
sudo nmap 10.129.2.28 -F -sU
```

- `-F` top 100 ports  
- `-sU` UDP scan

We often do not get a response back due to nmap sending empty datagrams to scanned ports, we only get an open response if the application/service is configured to do so.

We can say for a fact a port is indeed closed if we receive error code 3 (unreachable)

```sh
sudo nmap 10.129.2.28 -sU -Pn -n --disable-arp-ping --packet-trace -p 100 --reason 

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-15 16:25 CEST
SENT (0.0445s) UDP 10.10.14.2:63825 > 10.129.2.28:100 ttl=57 id=29925 iplen=28
RCVD (0.1498s) ICMP [10.129.2.28 > 10.10.14.2 Port unreachable (type=3/code=3) ] IP [ttl=64 id=11903 iplen=56 ]
Nmap scan report for 10.129.2.28
Host is up, received user-set (0.11s latency).

PORT    STATE  SERVICE REASON
100/udp closed unknown port-unreach ttl 64
MAC Address: DE:AD:00:00:BE:EF (Intel Corporate)

Nmap done: 1 IP address (1 host up) scanned in  0.15 seconds

```

**Version Scan `-sV`**

- identify versions, service names, and more details about target

```sh
sudo nmap 10.129.2.28 -Pn -n --disable-arp-ping --packet-trace -p 445 --reason  -sV
```

**Practice Questions**

Find all TCP ports on your target. Submit the total number of found TCP ports as the answer.

- Answer: 7  
- Methodology: `sudo nmap -p- target_ip`

Enumerate the hostname of your target and submit it as the answer. (case-sensitive)

- Answer: nix-nmap-default  
- Methodology: `sudo nmap -sC target_ip`; There's no specific flag to resolve the IP to a hostname. `-sC` is default scripts, from there I found the "Computer name" after the smb-os-discovery script.

## Saving Results of Scans

There are different formats for nmap scans:

- `-oN` normal output, .nmap file ext  
- `-oG` grepable output, .gnmap file ext  
- `-oX` XML output, .xml file ext

**Output in All Formats**

```sh
sudo nmap 10.129.2.28 -p- -oA filename
```

**Style Sheets**

- with XML output, we can create an HTML report that is easy to read, useful for docs  
- `xsltproc` is a great tool for this

```sh
xsltproc target.xml -o target.html
```

**Practice Questions**

Perform a full TCP port scan on your target and create an HTML report. Submit the number of the highest port as the answer.

- Answer: 31337  
- Methodology: `sudo nmap target_ip -p- -oA scan; xsltproc scan.xml -o scan.html`

## Service Enumeration

**Service Version Detection**

- recommended to to a quick port scan first, which causes less traffic (less chance for getting detected)  
- full port scan takes a long time

```sh
sudo nmap 10.129.2.28 -p- -sV
```

**Status Check**

```sh
sudo nmap 10.129.2.28 -p- -sV --stats-every=5s
```

- `--stats-every=5s` shows progress of scan every 5 seconds

**Verbosity**

```sh
sudo nmap 10.129.2.28 -p- -sV -v 
```

- `-v` verbose, increase verbosity level by appending more v's

## Banner Grabbing

Nmap (primarily) looks at the banners of scanner ports and prints them out, though if it CANNOT identify the version through the banner, nmap uses a signature-based matching system, taking much longer.

**Tcpdump**

```sh
sudo tcpdump -i eth0 host 10.10.14.2 and 10.129.2.28

tcpdump: verbose output suppressed, use -v or -vv for full protocol decode
listening on eth0, link-type EN10MB (Ethernet), capture size 262144 bytes

# intercepted traffic, gives uf more info:
18:28:07.128564 IP 10.10.14.2.59618 > 10.129.2.28.smtp: Flags [S], seq 1798872233, win 65535, options [mss 1460,nop,wscale 6,nop,nop,TS val 331260178 ecr 0,sackOK,eol], length 0
18:28:07.255151 IP 10.129.2.28.smtp > 10.10.14.2.59618: Flags [S.], seq 1130574379, ack 1798872234, win 65160, options [mss 1460,sackOK,TS val 1800383922 ecr 331260178,nop,wscale 7], length 0
18:28:07.255281 IP 10.10.14.2.59618 > 10.129.2.28.smtp: Flags [.], ack 1, win 2058, options [nop,nop,TS val 331260304 ecr 1800383922], length 0
18:28:07.319306 IP 10.129.2.28.smtp > 10.10.14.2.59618: Flags [P.], seq 1:36, ack 1, win 510, options [nop,nop,TS val 1800383985 ecr 331260304], length 35: SMTP: 220 inlane ESMTP Postfix (Ubuntu)
18:28:07.319426 IP 10.10.14.2.59618 > 10.129.2.28.smtp: Flags [.], ack 36, win 2058, options [nop,nop,TS val 331260368 ecr 1800383985], length 0
```

**Netcat**

```sh
nc -nv 10.129.2.28 25

Connection to 10.129.2.28 port 25 [tcp/*] succeeded!
220 inlane ESMTP Postfix (Ubuntu)
```

- `-v` for verbose  
- `-n` for disabling DNS/service name lookups

**Practice Questions**

Enumerate all ports and their services. One of the services contains the flag you have to submit as the answer.

- Answer: `HTB{pr0F7pDv3r510nb4nn3r}`  
- Methodology: 10.129.26.40 is the target, ran `sudo nmap -p- -sV 10.129.26.40`  
  - I was stuck for a while, banner grabbing all the ports with netcat and using smbclient to enumerate shares and users, but the entire time I was just impatient  
  - All I had to do was such: `nc -v 10.129.26.40 31337`, then run `list`. It hangs for a while, so I run `help`. Unsure which command specifically gave me the flag.

\==Note: look into making script to run a basic banner grab via netcat with python, entering basic commands like "help" and "list" and outputting this into a text file.==

## Nmap Scripting Engine (NSE)

Nmap's scripting engine, uses Lua to create scripts for interaction with certain services. 14 total categories of these scripts:

| Category | Description |
| :---- | :---- |
| auth | determination of authentication credentials |
| broadcast | (discover hosts, services, network config on a local network using broadcast/multicast packets rather than scanning IPs) ; scripts, which are used for host discovery by broadcasting and the discovered hosts, can be automatically added to the remaining scans |
| brute | executes scripts that try to log in to the respective service by brute-forcing with credentials |
| default | default scripts executed via `-sC` |
| discovery | evaluation of accessible services |
| dos | scripts used to check service for DoS vulnerabilities, used less as it harms the service |
| exploit | tries to exploit known vulnerabilities for the scanned port |
| external | uses external services for further processing |
| fuzzer | used to identify vulnerabilities and unexpected packet handling by sending different fields; takes a lot of time |
| intrusive | intrusive scripts that could negatively affect the target system |
| malware | checks if some malware infects the target system |
| safe | defensive scripts that do not perform intrusive and destructive access |
| version | extension for service detection |
| vuln | identification of specific vulnerabilities |
| **Default Scripts** |  |

```sh
sudo nmap <target> -sC
```

**Specific Scripts Category**

```sh
sudo nmap <target> --script <category>
```

**Defined Scripts**

```sh
sudo nmap <target> --script <script-name>,<script-name>,...
```

**Nmap Specifying Scripts**

```sh
sudo nmap 10.129.2.28 -p 25 --script banner,smtp-commands

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-16 23:21 CEST
Nmap scan report for 10.129.2.28
Host is up (0.050s latency).

PORT   STATE SERVICE
25/tcp open  smtp
|_banner: 220 inlane ESMTP Postfix (Ubuntu)
|_smtp-commands: inlane, PIPELINING, SIZE 10240000, VRFY, ETRN, STARTTLS, ENHANCEDSTATUSCODES, 8BITMIME, DSN, SMTPUTF8,
MAC Address: DE:AD:00:00:BE:EF (Intel Corporate)
```

- `--script banner,smtp-commands` uses specified NSE scripts

**Nmap Aggressive Scan**

```sh
sudo nmap 10.129.2.28 -p 80 -A
```

- `-A` performs service detection, OS detection, traceroute and uses defaults scripts to scan the target

**Vulnerability Assessment \- Vuln Category**

```sh
sudo nmap 10.129.2.28 -p 80 -sV --script vuln 

Nmap scan report for 10.129.2.28
Host is up (0.036s latency).

PORT   STATE SERVICE VERSION
80/tcp open  http    Apache httpd 2.4.29 ((Ubuntu))
| http-enum:
|   /wp-login.php: Possible admin folder
|   /readme.html: Wordpress version: 2
|   /: WordPress version: 5.3.4
|   /wp-includes/images/rss.png: Wordpress version 2.2 found.
|   /wp-includes/js/jquery/suggest.js: Wordpress version 2.5 found.
|   /wp-includes/images/blank.gif: Wordpress version 2.6 found.
|   /wp-includes/js/comment-reply.js: Wordpress version 2.7 found.
|   /wp-login.php: Wordpress login page.
|   /wp-admin/upgrade.php: Wordpress login page.
|_  /readme.html: Interesting, a readme.
|_http-server-header: Apache/2.4.29 (Ubuntu)
|_http-stored-xss: Couldn't find any stored XSS vulnerabilities.
| http-wordpress-users:
| Username found: admin
|_Search stopped at ID #25. Increase the upper limit if necessary with 'http-wordpress-users.limit'
| vulners:
|   cpe:/a:apache:http_server:2.4.29:
|       CVE-2019-0211   7.2 https://vulners.com/cve/CVE-2019-0211
|       CVE-2018-1312   6.8 https://vulners.com/cve/CVE-2018-1312
|       CVE-2017-15715  6.8 https://vulners.com/cve/CVE-2017-15715
<SNIP>
```

- `--script vuln`

**Practice Questions**

Use NSE and its scripts to find the flag that one of the services contain and submit it as the answer.

- Answer: `HTB{873nniuc71bu6usbs1i96as6dsv26}`  
- Methodology: I ran `sudo nmap -p- $target_ip` to get all the ports first. Then, I checked the hint, telling me to check port 80\. I then ran `sudo nmap -p80 -sV --script vuln $target_ip` and read through the output. I saw that it is vulnerable via http-enum, which is a robots.txt file. `nc -v $target_ip 80` and using `GET /robots.txt HTTP/1.1` results in an error, so running curl instead gets me the content.

## Nmap Performance

Important when we need to scan an extensive network or have to deal with low network bandwidth. We have various options to do so.

### Timeouts

- when nmap sends a packet, it takes some time (RTT/round trip time) to receive a response from the scanned port  
- nmap starts with a high timeout of 100ms (`--min-RTT-timeout`)

**Default Scan**

```sh
sudo nmap 10.129.2.0/24 -F

<SNIP>
Nmap done: 256 IP addresses (10 hosts up) scanned in 39.44 seconds
```

**Optimized Scan for RTT**

```sh
sudo nmap 10.129.2.0/24 -F --initial-rtt-timeout 50ms --max-rtt-timeout 100ms

<SNIP>
Nmap done: 256 IP addresses (8 hosts up) scanned in 12.29 seconds
```

- `--initial-rtt-timeout 50ms` sets the specified time value as initial RTT timeout  
- `--max-rtt-timeout 100ms` sets the specified time value as maximum RTT timeout  
- We found two less hosts due to optimization at the benefit of time

### Max Retries

- We can increase scan speed by specifying retry rate of sent packets (`--max-retries`)  
- Default value is 10, we are able to reduce it to 0  
- No response \= nmap will skip it now

**Default Scan**

```sh
sudo nmap 10.129.2.0/24 -F | grep "/tcp" | wc -l

23
```

**Reduced Retries Optimization**

```sh
sudo nmap 10.129.2.0/24 -F --max-retries 0 | grep "/tcp" | wc -l

21
```

- `--max-retries 0` sets the number of retries that will be performed during the scan  
- accelerating may have a negative effect on our results

### Rates

- If we know the bandwidth, we can work with the rate of the packets sent, thus being able to significantly speed up our scans  
- Useful in white-box pentests

**Default Scan**

```sh
sudo nmap 10.129.2.0/24 -F -oN tnet.default

<SNIP>
Nmap done: 256 IP addresses (10 hosts up) scanned in 29.83 seconds
```

**Optimized Scan for Bandwidth**

```sh
sudo nmap 10.129.2.0/24 -F -oN tnet.minrate300 --min-rate 300

<SNIP>
Nmap done: 256 IP addresses (10 hosts up) scanned in 8.67 seconds
```

- `--min-rate 300` sets the min number of packets to be sent per second

### Timing

- Some settings cannot always be optimized manually, such as in a black-box pentest environment  
- Nmap gives us 6 different timing tempaltes  
- Negative effects if scan is too aggressive  
- Default is `-T 3`

| Timing | Syntax |
| :---- | :---- |
| `-T paranoid` | `-T 0` |
| `-T sneaky` | `-T 1` |
| `-T polite` | `-T 2` |
| `-T normal` | `-T 3` |
| `-T aggressive` | `-T 4` |
| `-T insane` | `-T 5` |

## Firewall, IDS/IPS Evasion

Many ways to bypass firewall rules and IDS/IPS with Nmap. Fragmentation of packets, use of decoys, and more.

**Determining Firewalls and Their Rules**

- packets can either be dropped or rejected  
- dropped \= straight ignored  
- rejected \= elicit explicit response  
  - TCP returns with RST flag  
  - ICMP has error codes: Net Unreachable, Net prohibited, Host Unreachable, etc.  
- TCP ACK scan is harder to filter thru firewalls: firewall cannot determine whether the connection was first established from the external network or the internal network

**Example of SYN vs. ACK**

```sh
luigif@htb[/htb]$ sudo nmap 10.129.2.28 -p 21,22,25 -sS -Pn -n --disable-arp-ping --packet-trace

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-21 14:56 CEST
SENT (0.0278s) TCP 10.10.14.2:57347 > 10.129.2.28:22 S ttl=53 id=22412 iplen=44  seq=4092255222 win=1024 <mss 1460>
SENT (0.0278s) TCP 10.10.14.2:57347 > 10.129.2.28:25 S ttl=50 id=62291 iplen=44  seq=4092255222 win=1024 <mss 1460>
SENT (0.0278s) TCP 10.10.14.2:57347 > 10.129.2.28:21 S ttl=58 id=38696 iplen=44  seq=4092255222 win=1024 <mss 1460>
RCVD (0.0329s) ICMP [10.129.2.28 > 10.10.14.2 Port 21 unreachable (type=3/code=3) ] IP [ttl=64 id=40884 iplen=72 ]
RCVD (0.0341s) TCP 10.129.2.28:22 > 10.10.14.2:57347 SA ttl=64 id=0 iplen=44  seq=1153454414 win=64240 <mss 1460>
RCVD (1.0386s) TCP 10.129.2.28:22 > 10.10.14.2:57347 SA ttl=64 id=0 iplen=44  seq=1153454414 win=64240 <mss 1460>
SENT (1.1366s) TCP 10.10.14.2:57348 > 10.129.2.28:25 S ttl=44 id=6796 iplen=44  seq=4092320759 win=1024 <mss 1460>
Nmap scan report for 10.129.2.28
Host is up (0.0053s latency).

PORT   STATE    SERVICE
21/tcp filtered ftp
22/tcp open     ssh
25/tcp filtered smtp
MAC Address: DE:AD:00:00:BE:EF (Intel Corporate)

Nmap done: 1 IP address (1 host up) scanned in 0.07 seconds

# ACK

luigif@htb[/htb]$ sudo nmap 10.129.2.28 -p 21,22,25 -sA -Pn -n --disable-arp-ping --packet-trace

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-21 14:57 CEST
SENT (0.0422s) TCP 10.10.14.2:49343 > 10.129.2.28:21 A ttl=49 id=12381 iplen=40  seq=0 win=1024
SENT (0.0423s) TCP 10.10.14.2:49343 > 10.129.2.28:22 A ttl=41 id=5146 iplen=40  seq=0 win=1024
SENT (0.0423s) TCP 10.10.14.2:49343 > 10.129.2.28:25 A ttl=49 id=5800 iplen=40  seq=0 win=1024
RCVD (0.1252s) ICMP [10.129.2.28 > 10.10.14.2 Port 21 unreachable (type=3/code=3) ] IP [ttl=64 id=55628 iplen=68 ]
RCVD (0.1268s) TCP 10.129.2.28:22 > 10.10.14.2:49343 R ttl=64 id=0 iplen=40  seq=1660784500 win=0
SENT (1.3837s) TCP 10.10.14.2:49344 > 10.129.2.28:25 A ttl=59 id=21915 iplen=40  seq=0 win=1024
Nmap scan report for 10.129.2.28
Host is up (0.083s latency).

PORT   STATE      SERVICE
21/tcp filtered   ftp
22/tcp unfiltered ssh
25/tcp filtered   smtp
MAC Address: DE:AD:00:00:BE:EF (Intel Corporate)

Nmap done: 1 IP address (1 host up) scanned in 0.15 seconds

```

- we get RST flag because port 22 is open  
- TCP port 25, we don't get any packets back, indicating that the packet will be dropped

**Detecting IDS/IPS**

- passive monitoring systems  
- IPS systems are configured by sysadmin to independently prevent potential attacks automatically  
- Several virtual private servers (VPS) with different IP addresses are recommended to determine if such systems are on the target network during a pentest.  
- We can determine if an IPS is present in the target network by scanning from a single host (VPS). then if this host is blocked and no longer has access to the target network, we know that the admin has taken some security measures

**Decoys**

- sometimes admins block specific subnets from different regions in principle  
- Decoy scanning method `-D`: nmap blends our real IP address into a crowd of fake decoy IPs  
- Nmap generates various random IP addresses inserted into the IP header to disguise the origin of the packet sent, we can generate (RND) a specific number of IP addresses (such as 5\) separated by a colon, our real IP is then randomly placed between the gen'd IP addresses

**Decoy Scan**

```sh
sudo nmap 10.129.2.28 -p 80 -sS -Pn -n --disable-arp-ping --packet-trace -D RND:5
```

- `-D RND:5` generates 5 random IP addresses that indicates the source IP the connection comes from  
- the spoofed packets are often filtered out by ISPs and routers, even though they come from the same network range, thus we can also specify our VPS servers' IP addresses and use them in combination with "IP ID" manipulation in the IP headers to scan the target  
- we can also manually specify the source IP addresses (`-S`) to test if we get better results

**Testing Firewall Rule**

```sh
sudo nmap 10.129.2.28 -n -Pn -p445 -O

PORT    STATE    SERVICE
445/tcp filtered microsoft-ds
MAC Address: DE:AD:00:00:BE:EF (Intel Corporate)
Too many fingerprints match this host to give specific OS details
Network Distance: 1 hop
```

**Scan with Spoofed Source IP**

```sh
sudo nmap 10.129.2.28 -n -Pn -p 445 -O -S 10.129.2.200 -e tun0

PORT    STATE SERVICE
445/tcp open  microsoft-ds
MAC Address: DE:AD:00:00:BE:EF (Intel Corporate)
Warning: OSScan results may be unreliable because we could not find at least 1 open and 1 closed port
Aggressive OS guesses: Linux 2.6.32 (96%), Linux 3.2 - 4.9 (96%), Linux 2.6.32 - 3.10 (96%), Linux 3.4 - 3.10 (95%), Linux 3.1 (95%), Linux 3.2 (95%), AXIS 210A or 211 Network Camera (Linux 2.6.17) (94%), Synology DiskStation Manager 5.2-5644 (94%), Linux 2.6.32 - 2.6.35 (94%), Linux 2.6.32 - 3.5 (94%)
No exact OS matches for host (test conditions non-ideal).
Network Distance: 1 hop
```

- `-e tun0` sends all requests through the specified interface  
- as we can see, source IP with IP from internal network bypassed the firewall  
- `-S $IP` masks our identity, tests firewall rules from a trusted IP, sends only spoofed IP. Thus this is a blind scan because the target replies go to the spoofed IP  
- `-S` requires `-e` and `-Pn` to work

## DNS Proxying

- default, Nmap performs reverse DNS resolution unless otherwise specified  
- DNS queries are also passed in most cases, UDP port 53  
- due to IPv6 and DNSSEC expansions, may be made via TCP port 53  
- we can specify DNS server ourselves via `--dns-server <ns>,<ns>`  
  - very important if we find ourselves to be in a DMZ, the company's DNS servers are more trustworthy than external (internet) DNS  
  - use in tandem with `--source-port`

**SYN Scan of Filtered Port**

```sh
sudo nmap 10.129.2.28 -p50000 -sS -Pn -n --disable-arp-ping --packet-trace

Starting Nmap 7.80 ( https://nmap.org ) at 2020-06-21 22:50 CEST
SENT (0.0417s) TCP 10.10.14.2:33436 > 10.129.2.28:50000 S ttl=41 id=21939 iplen=44  seq=736533153 win=1024 <mss 1460>
SENT (1.0481s) TCP 10.10.14.2:33437 > 10.129.2.28:50000 S ttl=46 id=6446 iplen=44  seq=736598688 win=1024 <mss 1460>
Nmap scan report for 10.129.2.28
Host is up.

PORT      STATE    SERVICE
50000/tcp filtered ibm-db2

Nmap done: 1 IP address (1 host up) scanned in 2.06 seconds
```

**SYN Scan From DNS Port**

```sh
sudo nmap 10.129.2.28 -p50000 -sS -Pn -n --disable-arp-ping --packet-trace --source-port 53

SENT (0.0482s) TCP 10.10.14.2:53 > 10.129.2.28:50000 S ttl=58 id=27470 iplen=44  seq=4003923435 win=1024 <mss 1460>
RCVD (0.0608s) TCP 10.129.2.28:50000 > 10.10.14.2:53 SA ttl=64 id=0 iplen=44  seq=540635485 win=64240 <mss 1460>
Nmap scan report for 10.129.2.28
Host is up (0.013s latency).

PORT      STATE SERVICE
50000/tcp open  ibm-db2
MAC Address: DE:AD:00:00:BE:EF (Intel Corporate)

Nmap done: 1 IP address (1 host up) scanned in 0.08 seconds
```

- `--source-port 53` scans from specified port

We can see that the firewall accepts TCP port 53: connect with Netcat

```sh
ncat -nv --source-port 53 10.129.2.28 50000

Ncat: Version 7.80 ( https://nmap.org/ncat )
Ncat: Connected to 10.129.2.28:50000.
220 ProFTPd
```

**Firewall Evasion via Source Port**

```sh
sudo nmap -sS --source-port 53 $target_ip
```

- equivalently, `-g 53`  
- some poorly configured or stateless firewalls trust incoming traffic simply because it appears to come from a well-known, legitimate service port

**Firewall and IDS/IPS Evasion Labs**

**Easy Lab**

- "Now let's get practical. A company hired us to test their IT security defenses, including their IDS and IPS systems. Our client wants to increase their IT security and will, therefore, make specific improvements to their IDS/IPS systems after each successful test. We do not know, however, according to which guidelines these changes will be made. Our goal is to find out specific information from the given situations."

Our client wants to know if we can identify which operating system their provided machine is running on. Submit the OS name as the answer.

- Answer: Ubuntu  
- Methodology: I had quite some trouble with this so this is definitely not the most efficient way of solving this question. I first obviously went with the evasion commands, thus I ran a couple and had no avail. At first, I thought the OS would simply be MicroTik RouterOS, but it was wrong. I tried then spoofing the source port, IP, but I still couldn't quite get a different answer than MicroTik OS. I thought I got a bit closer by finding port 10001, then grabbing the banner manually, but that was also incorrect.  
- Working Method: I finally opted to do some searching online, and realized that scanning the service version could give a clue on the OS. Thus, I ran the same evasion commands, but this time appended `-sV`. Below is my final command

```sh
sudo nmap --source-port 53 --max-retries=1 -Pn -p- --disable-arp-ping -D RND:6 -O -sV $target_ip
Starting Nmap 7.95 ( https://nmap.org ) at 2026-12-22 15:08 EST
Warning: 10.129.26.67 giving up on port because retransmission cap hit (1).
Stats: 0:02:19 elapsed; 0 hosts completed (1 up), 1 undergoing Service Scan
Service scan Timing: About 66.67% done; ETC: 15:11 (0:00:50 remaining)
Nmap scan report for 10.129.26.67
Host is up (0.0072s latency).
Not shown: 64562 closed tcp ports (reset), 970 filtered tcp ports (no-response)
PORT      STATE SERVICE     VERSION
22/tcp    open  ssh         OpenSSH 7.6p1 Ubuntu 4ubuntu0.7 (Ubuntu Linux; protocol 2.0)
80/tcp    open  http        Apache httpd 2.4.29 ((Ubuntu))
10001/tcp open  scp-config?
1 service unrecognized despite returning data. If you know the service/version, please submit the following fingerprint at https://nmap.org/cgi-bin/submit.cgi?new-service :
SF-Port10001-TCP:V=7.95%I=7%D=12/22%Time=6B2AD8DE%P=x86_64-pc-linux-gnu%r(
SF:NULL,1F,"220\x20HTB{pr0F7pDv3r510nb4nn3r}\r\n")%r(GetRequest,1F,"220\x2
SF:0HTB{pr0F7pDv3r510nb4nn3r}\r\n");
Device type: general purpose|router
Running: Linux 4.X|5.X, MikroTik RouterOS 7.X
OS CPE: cpe:/o:linux:linux_kernel:4 cpe:/o:linux:linux_kernel:5 cpe:/o:mikrotik:routeros:7 cpe:/o:linux:linux_kernel:5.6.3
OS details: Linux 4.15 - 5.19, MikroTik RouterOS 7.2 - 7.5 (Linux 5.6.3)
Network Distance: 2 hops
Service Info: OS: Linux; CPE: cpe:/o:linux:linux_kernel

OS and Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
Nmap done: 1 IP address (1 host up) scanned in 207.95 seconds
```

**Medium Lab**

- "After we conducted the first test and submitted our results to our client, the administrators made some changes and improvements to the IDS/IPS and firewall. We could hear that the administrators were not satisfied with their previous configurations during the meeting, and they could see that the network traffic could be filtered more strictly."  
- Note: To successfully solve the exercise, we must use the UDP protocol on the VPN.

After the configurations are transferred to the system, our client wants to know if it is possible to find out our target's DNS server version. Submit the DNS server version of the target as the answer.

- Answer:`HTB{GoTtgUnyze9Psw4vGjcuMpHRp}`

Methodology:

- target\_ip=10.129.26.66  
- I ran the normal evasion commands, to no avail, until I read the note again (telling us to use the UDP protocol)  
- Thus, I appended `-sU` to my original command, and was able to get the answer:

```sh
sudo nmap $target_ip -D 10.129.26.67 -e tun0 -p53 -sV -Pn --source-port 53 -sU
Starting Nmap 7.95 ( https://nmap.org ) at 2026-12-22 15:20 EST
Nmap scan report for 10.129.26.66
Host is up (0.0080s latency).

PORT   STATE SERVICE VERSION
53/udp open  domain  (unknown banner: HTB{GoTtgUnyze9Psw4vGjcuMpHRp})
1 service unrecognized despite returning data. If you know the service/version, please submit the following fingerprint at https://nmap.org/cgi-bin/submit.cgi?new-service :
SF-Port53-UDP:V=7.95%I=7%D=12/22%Time=6B2ADBAD%P=x86_64-pc-linux-gnu%r(DNS
SF:VersionBindReq,57,"\0\x06\x85\0\0\x01\0\x01\0\x01\0\0\x07version\x04bin
SF:d\0\0\x10\0\x03\xc0\x0c\0\x10\0\x03\0\0\0\0\0\x1f\x1eHTB{GoTtgUnyze9Psw
SF:4vGjcuMpHRp}\xc0\x0c\0\x02\0\x03\0\0\0\0\0\x02\xc0\x0c")%r(DNSStatusReq
SF:uest,C,"\0\0\x90\x04\0\0\0\0\0\0\0\0")%r(DNS-SD,101,"\0\0\x80\x80\0\x01
SF:\0\0\0\r\0\0\t_services\x07_dns-sd\x04_udp\x05local\0\0\x0c\0\x01\0\0\x
SF:02\0\x01\x006\xee\x80\0\x14\x01H\x0cROOT-SERVERS\x03NET\0\0\0\x02\0\x01
SF:\x006\xee\x80\0\x04\x01C\xc0;\0\0\x02\0\x01\x006\xee\x80\0\x04\x01J\xc0
SF:;\0\0\x02\0\x01\x006\xee\x80\0\x04\x01G\xc0;\0\0\x02\0\x01\x006\xee\x80
SF:\0\x04\x01D\xc0;\0\0\x02\0\x01\x006\xee\x80\0\x04\x01M\xc0;\0\0\x02\0\x
SF:01\x006\xee\x80\0\x04\x01E\xc0;\0\0\x02\0\x01\x006\xee\x80\0\x04\x01A\x
SF:c0;\0\0\x02\0\x01\x006\xee\x80\0\x04\x01I\xc0;\0\0\x02\0\x01\x006\xee\x
SF:80\0\x04\x01L\xc0;\0\0\x02\0\x01\x006\xee\x80\0\x04\x01K\xc0;\0\0\x02\0
SF:\x01\x006\xee\x80\0\x04\x01B\xc0;\0\0\x02\0\x01\x006\xee\x80\0\x04\x01F
SF:\xc0;")%r(RPCCheck,C,"r\xfe\x98\x01\0\0\0\0\0\0\0\0")%r(NBTStat,105,"\x
SF:80\xf0\x80\x90\0\x01\0\0\0\r\0\0\x20CKAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA\0\
SF:0!\0\x01\0\0\x02\0\x01\x006\xee\x80\0\x14\x01A\x0cROOT-SERVERS\x03NET\0
SF:\0\0\x02\0\x01\x006\xee\x80\0\x04\x01K\xc0\?\0\0\x02\0\x01\x006\xee\x80
SF:\0\x04\x01D\xc0\?\0\0\x02\0\x01\x006\xee\x80\0\x04\x01C\xc0\?\0\0\x02\0
SF:\x01\x006\xee\x80\0\x04\x01H\xc0\?\0\0\x02\0\x01\x006\xee\x80\0\x04\x01
SF:I\xc0\?\0\0\x02\0\x01\x006\xee\x80\0\x04\x01E\xc0\?\0\0\x02\0\x01\x006\
SF:xee\x80\0\x04\x01L\xc0\?\0\0\x02\0\x01\x006\xee\x80\0\x04\x01B\xc0\?\0\
SF:0\x02\0\x01\x006\xee\x80\0\x04\x01G\xc0\?\0\0\x02\0\x01\x006\xee\x80\0\
SF:x04\x01M\xc0\?\0\0\x02\0\x01\x006\xee\x80\0\x04\x01J\xc0\?\0\0\x02\0\x0
SF:1\x006\xee\x80\0\x04\x01F\xc0\?");

Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
Nmap done: 1 IP address (1 host up) scanned in 38.31 seconds

```

**Hard Lab:**

- With our second test's help, our client was able to gain new insights and sent one of its administrators to a `training course` for `IDS/IPS` systems. As our client told us, the training would last `one week`. Now the administrator has taken all the necessary precautions and wants us to test this again because specific services must be changed, and the communication for the provided software had to be modified.

Now our client wants to know if it is possible to find out the version of the running services. Identify the version of service our client was talking about and submit the flag as the answer.

- Answer:

Methodology:

- target\_ip=10.129.26.86  
- I simply used the source-port bind to 53, and found port 50000 open. It suspiciously had no version information, so I went to banner grab manually  
- When I tried a simple `nc -v $target_ip 50000`, it would hang, so I knew it was related to the source port 53  
- My next command had the source IP of our Parrot machine and source port of 53 (mine:53 \-\> target:50000) which passed thru the firewall, only after sudo since it needs elevated permissions to create that connection

```sh
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-ipnbrszngy]─[~]
└──╼ [★]$ nc -nv -s 10.10.14.181 -p53 $target_ip 50000
nc: bind failed: Permission denied
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-ipnbrszngy]─[~]
└──╼ [★]$ sudo nc -nv -s 10.10.14.181 -p53 $target_ip 50000
Connection to 10.129.26.86 50000 port [tcp/*] succeeded!
list
help
220 HTB{kjnsdf2n982n1827eh76238s98di1w6}
530 Please login with USER and PASS
214-The following commands are recognized (* =>'s unimplemented):
214-CWD     XCWD    CDUP    XCUP    SMNT*   QUIT    PORT    PASV    
214-EPRT    EPSV    ALLO*   RNFR    RNTO    DELE    MDTM    RMD     
214-XRMD    MKD     XMKD    PWD     XPWD    SIZE    SYST    HELP    
214-NOOP    FEAT    OPTS    AUTH*   CCC*    CONF*   ENC*    MIC*    
214-PBSZ*   PROT*   TYPE    STRU    MODE    RETR    STOR    STOU    
214-APPE    REST    ABOR    USER    PASS    ACCT*   REIN*   LIST    
214-NLST    STAT    SITE    MLSD    MLST    
214 Direct comments to root@nix-nmap-hard

```

