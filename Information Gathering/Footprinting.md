## Enumeration Principles

- Our goal is not to get at the systems but to find all the ways to get there.  
  - What can we see?  
  - What reasons can we have for seeing it?  
  - What image does what we see create for us?  
  - What do we gain from it?  
  - How can we use it?  
  - What can we not see?  
  - What reasons can there be that we do not see?  
  - What image results for us from what we do not see?  
- There is more than meets the eye \- consider all POVs.  
- Distinguish between what we can and cannot see.  
- There are always ways to gain more information \- understand the target.

## Enumeration Methodology

- 3 different levels of enumeration:  
  - Infrastructure-based  
  - Host-Based  
  - OS-based

**Layers of Enumeration:**

| Layer | Desc | Categories | Goal |
| :---- | :---- | :---- | :---- |
| 1\. Internet Presence | as the name implies plus externally accessible infrastructure | Domains, Subdomains, vHosts, ASN, Netblocks, IP Addresses, Cloud Instances, Security Measures | `The goal of this layer is to identify all possible target systems and interfaces that can be tested.` |
| 2\. Gateway | Identify the possible security measures to protect the company's external and internal infrastructure | Firewalls, DMZ, IPS/IDS, EDR, Proxies, NAC, Network Segmentation, VPN, Cloudflare | `The goal is to understand what we are dealing with and what we have to watch out for.` |
| 3\. Accessible Services | Identify accessible interfaces and services that are hosted externally or internally. | Service Type, Functionality, Configuration, Port, Version, Interface | `This layer aims to understand the reason and functionality of the target system and gain the necessary knowledge to communicate with it and exploit it for our purposes effectively.` |
| 4\. Processes | Identify the internal ps, sources, and destinations associated with the services | PID, Processed Data, Tasks, Source, Destination | `The goal here is to understand these factors and identify the dependencies between them.` |
| 5\. Privileges | Identification of the internal permissions/privileges to the accessible services | Groups, Users, Permissions, Restrictions, Environment | `It is crucial to identify these and understand what is and is not possible with these privileges.` |
| 6\. OS Setup | Identification of the internal components and systems setup | OS Type, Patch Level, Network config, OS Environment, Configuration files, sensitive private files | `The goal here is to see how the administrators manage the systems and what sensitive internal information we can glean from them.` |

## Domain Information

- understand entire company functionality, which tech/structures are needed for services to be offered successfully  
- passively gathering information

Additional strategies: check the `OSINT: Corporate Recon` module

## Online Presence

- first point of presence: SSL certificate from the company's main website  
  - includes more than just a subdomain  
- `crt.sh` is another source to find more subdomains \- Certificate Transparency Logs  
- Certificate Transparency: process to enable the verification of issued digital certs for encrypted Internet connections (RFC 6962\)

**Certificate Transparency Logs via CLI**

```sh
curl -s https://crt.sh/\?q\=inlanefreight.com\&output\=json | jq .

[
  {
    "issuer_ca_id": 23451835427,
    "issuer_name": "C=US, O=Let's Encrypt, CN=R3",
    "common_name": "matomo.inlanefreight.com",
    "name_value": "matomo.inlanefreight.com",
    "id": 50815783237226155,
    "entry_timestamp": "2021-08-21T06:00:17.173",
    "not_before": "2021-08-21T05:00:16",
    "not_after": "2021-11-19T05:00:15",
    "serial_number": "03abe9017d6de5eda90"
  },
  {
    "issuer_ca_id": 6864563267,
    "issuer_name": "C=US, O=Let's Encrypt, CN=R3",
    "common_name": "matomo.inlanefreight.com",
    "name_value": "matomo.inlanefreight.com",
    "id": 5081529377,
    "entry_timestamp": "2021-08-21T06:00:16.932",
    "not_before": "2021-08-21T05:00:16",
    "not_after": "2021-11-19T05:00:15",
    "serial_number": "03abe90104e271c98a90"
  },
  {
    "issuer_ca_id": 113123452,
    "issuer_name": "C=US, O=Let's Encrypt, CN=R3",
    "common_name": "smartfactory.inlanefreight.com",
    "name_value": "smartfactory.inlanefreight.com",
    "id": 4941235512141012357,
    "entry_timestamp": "2021-07-27T00:32:48.071",
    "not_before": "2021-07-26T23:32:47",
    "not_after": "2021-10-24T23:32:45",
    "serial_number": "044bac5fcc4d59329ecbbe9043dd9d5d0878"
  },
  { ... SNIP ...
```

**Filter by Unique Subdomains**

```sh
curl -s https://crt.sh/\?q\=inlanefreight.com\&output\=json | jq . | grep name | cut -d":" -f2 | grep -v "CN=" | cut -d'"' -f2 | awk '{gsub(/\\n/,"\n");}1;' | sort -u

account.ttn.inlanefreight.com
blog.inlanefreight.com
bots.inlanefreight.com
console.ttn.inlanefreight.com
ct.inlanefreight.com
data.ttn.inlanefreight.com
*.inlanefreight.com
inlanefreight.com
integrations.ttn.inlanefreight.com
iot.inlanefreight.com
mails.inlanefreight.com
marina.inlanefreight.com
marina-live.inlanefreight.com
matomo.inlanefreight.com
next.inlanefreight.com
noc.ttn.inlanefreight.com
preview.inlanefreight.com
shop.inlanefreight.com
smartfactory.inlanefreight.com
ttn.inlanefreight.com
vx.inlanefreight.com
www.inlanefreight.com
```

**Finding Company Hosted Servers**

```sh
for i in $(cat subdomainlist);do host $i | grep "has address" | grep inlanefreight.com | cut -d" " -f1,4;done
```

**Shodan IP List**

```sh
for i in $(cat subdomainlist);do host $i | grep "has address" | grep inlanefreight.com | cut -d" " -f4 >> ip-addresses.txt;done

for i in $(cat ip-addresses.txt);do shodan host $i;done
```

- shodan is used to find IoT devices (permanently connected to the internet)  
- surveillance cameras, servers, smart home systems, etc.  
- open ports such as ftp, ssh, snmp, telnet, rtsp, sip are searched

**DNS Records**

```sh
dig any inlanefreight.com
```

- returns DNS records (A, MX, TXT, SOA, etc.)  
- A records: IP address that points to a specific domain  
- NS: show which name servers are used to resolve the FQDN to IP addresses, most providers use their own name server  
- TXT: usually has. verification keys as well as security aspects for DNS such as  SPF, DKIM, DMARC

## Cloud Resources

Vulnerable Cloud Resources

- S3 Buckets (AWS)  
- blobs (Azure)  
- cloud storage (GCP)

**Finding Company Hosted Servers (cloud)**

```sh
for i in $(cat subdomainlist);do host $i | grep "has address" | grep inlanefreight.com | cut -d" " -f1,4;done

s3-website-us-west-2.amazonaws.com 10.129.95.250
```

**Google Dorks**

- another way to find cloud storage  
- use dorks like `inurl:` and `intext:` 

```sh
# Google Search for AWS
intext:[redacted] inurl:amazonaws.com

# Google Search for Azure
intext:[redacted] inurl:blob.core.windows.net
```

**Source Code**

- can also find cloud resources as URLs in the webpage source

```html
<link rel="dns-prefetc" href="//[redacted].blob.core.windows.net"/>
```

**Third-Party Results**

- domain.glass is used to tell us about a company's infrastructure  
- GrayHatWarfare: discover AWS, Azure, GCP, sort and filter. Passively discover what files are stored on the given cloud storage  
- many companies like to use abbreviations of their company name  
- can see leaked private and public SSH keys

## Staff

- search for employees on social media platforms  
- reveals teams' infrastructure \+ makeup  
- we can assess each person's focus (role) based on skills  
- analyze posts/material shared  
- LinkedIn or Xing

**LinkedIn \- Job Postings**

- job postings tell us a lot about their infrastructure

```
Required Skills/Knowledge/Experience:

* 3-10+ years of experience on professional software development projects.

« An active US Government TS/SCI Security Clearance (current SSBI) or eligibility to obtain TS/SCI within nine months.
« Bachelor's degree in computer science/computer engineering with an engineering/math focus or another equivalent field of discipline.
« Experience with one or more object-oriented languages (e.g., Java, C#, C++).
« Experience with one or more scripting languages (e.g., Python, Ruby, PHP, Perl).
« Experience using SQL databases (e.g., PostgreSQL, MySQL, SQL Server, Oracle).
« Experience using ORM frameworks (e.g., SQLAIchemy, Hibernate, Entity Framework).
« Experience using Web frameworks (e.g., Flask, Django, Spring, ASP.NET MVC).
« Proficient with unit testing and test frameworks (e.g., pytest, JUnit, NUnit, xUnit).
« Service-Oriented Architecture (SOA)/microservices & RESTful API design/implementation.
« Familiar and comfortable with Agile Development Processes.
« Familiar and comfortable with Continuous Integration environments.
« Experience with version control systems (e.g., Git, SVN, Mercurial, Perforce).

Desired Skills/Knowledge/ Experience:

« CompTIA Security+ certification (or equivalent).
« Experience with Atlassian suite (Confluence, Jira, Bitbucket).
« Algorithm Development (e.g., Image Processing algorithms).
« Software security.
« Containerization and container orchestration (Docker, Kubernetes, etc.)
« Redis.
« NumPy.
```

- tech stack revealed, note the languages and frameworks

## FTP

- one of the oldest protocols on the internet  
- port 20: for data transmission, port 21: for client commands with server  
- active mode: client establishes connection, server responds back  
- passive mode: for when server is behind firewall that blocks external/outgoing connections

**TFTP**

- no user authentication  
- uses UDP  
- sets limits based solely on read/write permissions of a file  
- only used in local and protected networks

```sh
# TFTP commands
connect # sets the remote host and optionally the port
get # transfers from remote to local
put # transfers from local onto remote
quit
status # shows current status including current transfer mode (ascii or binary), connection status, time-out value, etc.
verbose
```

**vsFTPd**

- default config found at `/etc/vsftpd.conf`

| Setting | Description |
| :---- | :---- |
| `listen=NO` | run from inetd or as a standalone daemon? |
| `listen_ipv6=YES` | listen on IPv6? |
| `anonymous_enable=NO` | enable anonymous access? |
| `local_enable=YES` | allow local users to log in? |
| `dirmessage_enable=YES` | display AD messages when users go into certain directories? |
| `use_localtime=YES` | use local time? |
| `xferlog_enable=YES` | activate logging of uploads/downloads? |
| `connect_from_port_20=YES` | connect from port 20? |
| `secure_chroot_dir=/var/run/vsftpd/empty` | name of an empty directory |
| `pam_service_name=vsftpd` | name of PAM service vsftpd will use |
| `rsa_cert_file=/etc/ssl/certs/ssl-cert-snakeoil.pem` | location of the RSA cert to use for SSL encrypted connections |
| `rsa_private_key_file=/etc/ssl/private/ssl-cert-snakeoil.key` |  |
| `ssl_enable=NO` |  |

- also a file called `/etc/ftpusers` (file that can deny certain users access to FTP service)

**Dangerous Settings**

- use of anonymous account is present in internal environments/infra where all the participants are known  
- anonymous account is used for testing  
- anonymous optional settings below

| Setting | Description |
| :---- | :---- |
| `anonymous_enable=YES` | Allowing anonymous login? |
| `anon_upload_enable=YES` | Allowing anonymous to upload files? |
| `anon_mkdir_write_enable=YES` | Allowing anonymous to create new directories? |
| `no_anon_password=YES` | Do not ask anonymous for password? |
| `anon_root=/home/username/ftp` | Directory for anonymous. |
| `write_enable=YES` | Allow the usage of FTP commands: STOR, DELE, RNFR, RNTO, MKD, RMD, APPE, and SITE? |
| **Anonymous Login \+  vsFTPd Status** |  |

```sh
ftp 10.129.14.136

ftp> status

Connected to 10.129.14.136.
No proxy connection.
Connecting using address family: any.
Mode: stream; Type: binary; Form: non-print; Structure: file
Verbose: on; Bell: off; Prompting: on; Globbing: on
Store unique: off; Receive unique: off
Case: off; CR stripping: on
Quote control characters: on
Ntrans: off
Nmap: off
Hash mark printing: off; Use of PORT cmds: on
Tick counter printing: off
```

**vsFTPd Debug and Trace**

```sh
ftp> debug

Debugging on (debug=1).


ftp> trace

Packet tracing on.


ftp> ls

---> PORT 10,10,14,4,188,195
200 PORT command successful. Consider using PASV.
---> LIST
150 Here comes the directory listing.
-rw-rw-r--    1 1002     1002      8138592 Sep 14 16:54 Calender.pptx
drwxrwxr-x    2 1002     1002         4096 Sep 14 17:03 Clients
drwxrwxr-x    2 1002     1002         4096 Sep 14 16:50 Documents
drwxrwxr-x    2 1002     1002         4096 Sep 14 16:50 Employees
-rw-rw-r--    1 1002     1002           41 Sep 14 16:45 Important Notes.txt
226 Directory send OK.
```

Related Configuration:

| Setting | Description |
| :---- | :---- |
| `dirmessage_enable=YES` | Show a message when they first enter a new directory? |
| `chown_uploads=YES` | Change ownership of anonymously uploaded files? |
| `chown_username=username` | User who is given ownership of anonymously uploaded files. |
| `local_enable=YES` | Enable local users to login? |
| `chroot_local_user=YES` | Place local users into their home directory? |
| `chroot_list_enable=YES` | Use a list of local users that will be placed in their home directory? |
| `hide_ids=YES` | All user and group information in directory listings will be displayed as "ftp". |
| `ls_recurse_enable=YES` | Allows the use of recurse listings. |

**Hiding IDs (YES)**

```sh
ftp> ls

---> TYPE A
200 Switching to ASCII mode.
ftp: setsockopt (ignored): Permission denied
---> PORT 10,10,14,4,223,101
200 PORT command successful. Consider using PASV.
---> LIST
150 Here comes the directory listing.
-rw-rw-r--    1 ftp     ftp      8138592 Sep 14 16:54 Calender.pptx
drwxrwxr-x    2 ftp     ftp         4096 Sep 14 17:03 Clients
drwxrwxr-x    2 ftp     ftp         4096 Sep 14 16:50 Documents
drwxrwxr-x    2 ftp     ftp         4096 Sep 14 16:50 Employees
-rw-rw-r--    1 ftp     ftp           41 Sep 14 16:45 Important Notes.txt
-rw-------    1 ftp     ftp            0 Sep 15 14:57 testupload.txt
226 Directory send OK.
```

- the UID and GUID representation of a service will be overwritten  
- this is a security feature to prevent local usernames from being revealed (disclosure of usernames could lead to bruteforcing, though `fail2ban` is common now)

**Recursive Listing**

```sh
ftp> ls -R
```

- better overview of FTP directory structure, great for seeing all visible content at one time  
- good for scoping out files \+ permissions

**Download All Available Files**

```sh
wget -m --no-passive ftp://anonymous:anonymous@10.129.14.136
```

- useful if FTP server has many different files in a larger folder structure  
- causes alarms because this is anomalous behavior

**Checking Upload Permissions**

- it is common that files are synced, and devs have quick access to files  
- ability to upload files to the FTP server connected to a web server \= increases likelihood of gaining direct access to webserver, perhaps even a rev shell

```sh
touch testupload.txt

ftp> put testupload.txt

local: testupload.txt remote: testupload.txt
---> PORT 10,10,14,4,184,33
200 PORT command successful. Consider using PASV.
---> STOR testupload.txt
150 Ok to send data.
226 Transfer complete.

ftp> ls

---> TYPE A
200 Switching to ASCII mode.
---> PORT 10,10,14,4,223,101
200 PORT command successful. Consider using PASV.
---> LIST
150 Here comes the directory listing.
-rw-rw-r--    1 1002     1002      8138592 Sep 14 16:54 Calender.pptx
drwxrwxr-x    2 1002     1002         4096 Sep 14 17:03 Clients
drwxrwxr-x    2 1002     1002         4096 Sep 14 16:50 Documents
drwxrwxr-x    2 1002     1002         4096 Sep 14 16:50 Employees
-rw-rw-r--    1 1002     1002           41 Sep 14 16:45 Important Notes.txt
-rw-------    1 1002     133             0 Sep 15 14:57 testupload.txt
226 Directory send OK.
```

## Footprinting FTP

**Nmap Update Sripts**

```sh
sudo nmap --script--updatedb
```

**Nmap Find Scripts**

- usually located in `/usr/share/nmap/scripts`

```sh
find / -type f -name ftp* 2>/dev/null | grep scripts

/usr/share/nmap/scripts/ftp-syst.nse
/usr/share/nmap/scripts/ftp-vsftpd-backdoor.nse
/usr/share/nmap/scripts/ftp-vuln-cve2010-4221.nse
/usr/share/nmap/scripts/ftp-proftpd-backdoor.nse
/usr/share/nmap/scripts/ftp-bounce.nse
/usr/share/nmap/scripts/ftp-libopie.nse
/usr/share/nmap/scripts/ftp-anon.nse
/usr/share/nmap/scripts/ftp-brute.nse
```

**Nmap Port Scan 21**

```sh
sudo nmap -sV -p21 -sC -A 10.129.14.136

Starting Nmap 7.80 ( https://nmap.org ) at 2021-09-16 18:12 CEST
Nmap scan report for 10.129.14.136
Host is up (0.00013s latency).

PORT   STATE SERVICE VERSION
21/tcp open  ftp     vsftpd 2.0.8 or later
| ftp-anon: Anonymous FTP login allowed (FTP code 230)
| -rwxrwxrwx    1 ftp      ftp       8138592 Sep 16 17:24 Calendar.pptx [NSE: writeable]
| drwxrwxrwx    4 ftp      ftp          4096 Sep 16 17:57 Clients [NSE: writeable]
| drwxrwxrwx    2 ftp      ftp          4096 Sep 16 18:05 Documents [NSE: writeable]
| drwxrwxrwx    2 ftp      ftp          4096 Sep 16 17:24 Employees [NSE: writeable]
| -rwxrwxrwx    1 ftp      ftp            41 Sep 16 17:24 Important Notes.txt [NSE: writeable]
|_-rwxrwxrwx    1 ftp      ftp             0 Sep 15 14:57 testupload.txt [NSE: writeable]
| ftp-syst: 
|   STAT: 
| FTP server status:
|      Connected to 10.10.14.4
|      Logged in as ftp
|      TYPE: ASCII
|      No session bandwidth limit
|      Session timeout in seconds is 300
|      Control connection is plain text
|      Data connections will be plain text
|      At session startup, client count was 2
|      vsFTPd 3.0.3 - secure, fast, stable
|_End of status
```

- the default script is based on the service's fingerprints, responses, standard ports

**Nmap Script Trace**

- lets us see what commands Nmap sends, what ports are used, what responses we get

```sh
sudo nmap -sV -p21 -sC -A 10.129.14.136 --script-trace

Starting Nmap 7.80 ( https://nmap.org ) at 2021-09-19 13:54 CEST                                                                                                                                                   
NSOCK INFO [11.4640s] nsock_trace_handler_callback(): Callback: CONNECT SUCCESS for EID 8 [10.129.14.136:21]                                   
NSOCK INFO [11.4640s] nsock_trace_handler_callback(): Callback: CONNECT SUCCESS for EID 16 [10.129.14.136:21]             
NSOCK INFO [11.4640s] nsock_trace_handler_callback(): Callback: CONNECT SUCCESS for EID 24 [10.129.14.136:21]
NSOCK INFO [11.4640s] nsock_trace_handler_callback(): Callback: CONNECT SUCCESS for EID 32 [10.129.14.136:21]
NSOCK INFO [11.4640s] nsock_read(): Read request from IOD #1 [10.129.14.136:21] (timeout: 7000ms) EID 42
NSOCK INFO [11.4640s] nsock_read(): Read request from IOD #2 [10.129.14.136:21] (timeout: 9000ms) EID 50
NSOCK INFO [11.4640s] nsock_read(): Read request from IOD #3 [10.129.14.136:21] (timeout: 7000ms) EID 58
NSOCK INFO [11.4640s] nsock_read(): Read request from IOD #4 [10.129.14.136:21] (timeout: 11000ms) EID 66
NSE: TCP 10.10.14.4:54226 > 10.129.14.136:21 | CONNECT
NSE: TCP 10.10.14.4:54228 > 10.129.14.136:21 | CONNECT
NSE: TCP 10.10.14.4:54230 > 10.129.14.136:21 | CONNECT
NSE: TCP 10.10.14.4:54232 > 10.129.14.136:21 | CONNECT
NSOCK INFO [11.4660s] nsock_trace_handler_callback(): Callback: READ SUCCESS for EID 50 [10.129.14.136:21] (41 bytes): 220 Welcome to HTB-Academy FTP service...
NSOCK INFO [11.4660s] nsock_trace_handler_callback(): Callback: READ SUCCESS for EID 58 [10.129.14.136:21] (41 bytes): 220 Welcome to HTB-Academy FTP service...
NSE: TCP 10.10.14.4:54228 < 10.129.14.136:21 | 220 Welcome to HTB-Academy FTP service.
```

**Interacting with FTP**

```sh
nc -nv 10.129.14.136 21

telnet 10.129.14.136 21
```

**SSL with FTP**

```sh
openssl s_client -connect 10.129.14.136:21 -starttls ftp
```

- we need a client that can handle TLS/SSL  
- we use openssl (we can also see the SSL cert)  
- SSL cert allows us to recognize the hostname and in most cases an email as well for the company

**Practice Questions**

Which version of the FTP server is running on the target system? Submit the entire banner as the answer.

- Answer: `InFreight FTP v1.1` Methodology:  
- target=10.129.202.5  
- Started with an nmap scan: `sudo nmap -p21 $target -sC -sV`  
- Output showed that port 21 is filtered, I will now attempt to evade the firewall  
- False positive, my IP target was wrong.  
- anyways, I was unable to get the version via nmap, so I'll grab the banner via nc  
- nc output: `InFreight FTP v1.1`

Enumerate the FTP server and find the flag.txt file. Submit the contents of it as the answer.

- `HTB{b7skjr4c76zhsds7fzhd4k3ujg7nhdjre}` Methodology:  
- password required for root (`ftp $target`)  
- password not required for anonymous (user)  
- ls \-r, get flag.txt

## SMB

- client-server protocol  
- enables client to communicate with other participants in the same network to access files or services shared with it on the network  
- other system must also have SMB and processed the client request using an SMB server application  
- both parties must establish connection  
- TCP  
- ACLs (execute, read, full access) for individual/groups  
- TCP 137, 138, 139 via NetBIOS

## Samba

- alternative implementation of the SMB server  
- developed for Unix-based OS's  
- implements Common Internet File System (CIFS)  
- TCP 445

**Workgroup**

- a workgroup is a group name that identifies arbitrary collection of computers and their resources on an SMB network  
- can be multiple on the network at any given time

**Default Configuration**

- located in `/etc/samba/smb.conf`

```sh
cat /etc/samba/smb.conf | grep -v "#\|\;" 

[global]
   workgroup = DEV.INFREIGHT.HTB
   server string = DEVSMB
   log file = /var/log/samba/log.%m
   max log size = 1000
   logging = file
   panic action = /usr/share/samba/panic-action %d

   server role = standalone server
   obey pam restrictions = yes
   unix password sync = yes

   passwd program = /usr/bin/passwd %u
   passwd chat = *Enter\snew\s*\spassword:* %n\n *Retype\snew\s*\spassword:* %n\n *password\supdated\ssuccessfully* .

   pam password change = yes
   map to guest = bad user
   usershare allow guests = yes

[printers]
   comment = All Printers
   browseable = no
   path = /var/spool/samba
   printable = yes
   guest ok = no
   read only = yes
   create mask = 0700

[print$]
   comment = Printer Drivers
   path = /var/lib/samba/printers
   browseable = yes
   read only = yes
   guest ok = no
```

- two shares that are intended for printers  
- global settings used for all  
- in the individual shares, the global settings can be overwritten, likely to be configured incorrectly

| Setting | Desc. |
| :---- | :---- |
| `[sharename]` | The name of the network share. |
| `workgroup = WORKGROUP/DOMAIN` | Workgroup that will appear when clients query. |
| `path = /path/here/` | The directory to which user is to be given access. |
| `server string = STRING` | The string that will show up when a connection is initiated. |
| `unix password sync = yes` | Synchronize the UNIX password with the SMB password? |
| `usershare allow guests = yes` | Allow non-authenticated users to access defined share? |
| `map to guest = bad user` | What to do when a user login request doesn't match a valid UNIX user? |
| `browseable = yes` | Should this share be shown in the list of available shares? |
| `guest ok = yes` | Allow connecting to the service without using a password? |
| `read only = yes` | Allow users to read files only? |
| `create mask = 0700` | What permissions need to be set for newly created files? |
| **Dangerous Settings** |  |

| Setting | Description |
| :---- | :---- |
| `browseable = yes` | Allow listing available shares in the current share? |
| `read only = no` | Forbid the creation and modification of files? |
| `writable = yes` | Allow users to create and modify files? |
| `guest ok = yes` | Allow connecting to the service without using a password? |
| `enable privileges = yes` | Honor privileges assigned to specific SID? |
| `create mask = 0777` | What permissions must be assigned to the newly created files? |
| `directory mask = 0777` | What permissions must be assigned to the newly created directories? |
| `logon script = script.sh` | What script needs to be executed on the user's login? |
| `magic script = script.sh` | Which script should be executed when the script gets closed? |
| `magic output = script.out` | Where the output of the magic script needs to be stored? |

- after adjusting smb.conf, you must restart the service to take effect  
- `sudo systemctl restart smbd`

**SMBclient \- Null Session**

```sh
smbclient -N -L //10.129.14.128

        Sharename       Type      Comment
        ---------       ----      -------
        print$          Disk      Printer Drivers
        home            Disk      INFREIGHT Samba
        dev             Disk      DEVenv
        notes           Disk      CheckIT
        IPC$            IPC       IPC Service (DEVSM)
SMB1 disabled -- no workgroup available
```

- `-L` will display a list of the server's shares  
- `-N` is null session: anonymous access (no user or pass input)  
- `print$` and `IPC$` included by default (in basic settings)

**SMBclient \- help**

```sh
smbclient //10.129.14.128/notes

Enter WORKGROUP\<username>'s password: 
Anonymous login successful
Try "help" to get a list of possible commands.


smb: \> help

?              allinfo        altname        archive        backup         
blocksize      cancel         case_sensitive cd             chmod          
chown          close          del            deltree        dir            
du             echo           exit           get            getfacl        
geteas         hardlink       help           history        iosize         
lcd            link           lock           lowercase      ls             
l              mask           md             mget           mkdir          
more           mput           newer          notify         open           
posix          posix_encrypt  posix_open     posix_mkdir    posix_rmdir    
posix_unlink   posix_whoami   print          prompt         put            
pwd            q              queue          quit           readlink       
rd             recurse        reget          rename         reput          
rm             rmdir          showacls       setea          setmode        
scopy          stat           symlink        tar            tarmode        
timeout        translate      unlock         volume         vuid           
wdel           logon          listconnect    showconnect    tcon           
tdis           tid            utimes         logoff         ..             
!            


smb: \> ls

  .                                   D        0  Wed Sep 22 18:17:51 2021
  ..                                  D        0  Wed Sep 22 12:03:59 2021
  prep-prod.txt                       N       71  Sun Sep 19 15:45:21 2021

                30313412 blocks of size 1024. 16480084 blocks available

```

- we can use `get` command to pull files we want onto local  
- `help` lists all possible commands we can execute

**smbstatus**

```sh
smbstatus

Samba version 4.11.6-Ubuntu
PID     Username     Group        Machine                                   Protocol Version  Encryption           Signing              
----------------------------------------------------------------------------------------------------------------------------------------
75691   sambauser    samba        10.10.14.4 (ipv4:10.10.14.4:45564)      SMB3_11           -                    -                    

Service      pid     Machine       Connected at                     Encryption   Signing     
---------------------------------------------------------------------------------------------
notes        75691   10.10.14.4   Do Sep 23 00:12:06 2021 CEST     -            -           

No locked files
```

- we can check connections: samba version, from who, which host, which share the client is connected  
- important info to know when we have entered a subnet that others can still access  
- samba server acts as a member of a Windows domain  
- 1 domain \-\> \>= 1 DC (usually Windows NT Server)  
  - keeps track of users/passwords in `NTDS.dit` and `SAM` (Security Authentication Module)  
- only works as root

## Footprinting SMB

**Nmap Default Scripts on SMB (port 139,445)**

```sh
sudo nmap 10.129.14.128 -sV -sC -p139,445

Starting Nmap 7.80 ( https://nmap.org ) at 2021-09-19 15:15 CEST
Nmap scan report for sharing.inlanefreight.htb (10.129.14.128)
Host is up (0.00024s latency).

PORT    STATE SERVICE     VERSION
139/tcp open  netbios-ssn Samba smbd 4.6.2
445/tcp open  netbios-ssn Samba smbd 4.6.2
MAC Address: 00:00:00:00:00:00 (VMware)

Host script results:
|_nbstat: NetBIOS name: HTB, NetBIOS user: <unknown>, NetBIOS MAC: <unknown> (unknown)
| smb2-security-mode: 
|   2.02: 
|_    Message signing enabled but not required
| smb2-time: 
|   date: 2021-09-19T13:16:04
|_  start_date: N/A

Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
Nmap done: 1 IP address (1 host up) scanned in 11.35 seconds

```

- not much info  
- we need to use other tools, like `rpcclient`, to interact with the service manually

**Remote Procedure Call (RPC)**

- tool for work-sharing in networks, client-server  
- MS-RPC functions

**RPCclient**

- allows us to execute specific functions on SMB server so we can get more info

```sh
rpcclient -U "" 10.129.14.128
```

- `-U` denotes the user, in this case is the null user

Basic Queries below:

| Query | Description |
| :---- | :---- |
| `srvinfo` | Server information. |
| `enumdomains` | Enumerate all domains that are deployed in the network. |
| `querydominfo` | Provides domain, server, and user information of deployed domains. |
| `netshareenumall` | Enumerates all available shares. |
| `netsharegetinfo <share>` | Provides information about a specific share. |
| `enumdomusers` | Enumerates all domain users. |
| `queryuser <RID>` | Provides information about a specific user. |
| **RPCclient \- Enumeration** |  |

- shows info that can be leaked to anonymous user

```sh
rpcclient $> srvinfo

        DEVSMB         Wk Sv PrQ Unx NT SNT DEVSM
        platform_id     :       500
        os version      :       6.1
        server type     :       0x809a03
        
        
rpcclient $> enumdomains

name:[DEVSMB] idx:[0x0]
name:[Builtin] idx:[0x1]


rpcclient $> querydominfo

Domain:         DEVOPS
Server:         DEVSMB
Comment:        DEVSM
Total Users:    2
Total Groups:   0
Total Aliases:  0
Sequence No:    1632361158
Force Logoff:   -1
Domain Server State:    0x1
Server Role:    ROLE_DOMAIN_PDC
Unknown 3:      0x1


rpcclient $> netshareenumall

netname: print$
        remark: Printer Drivers
        path:   C:\var\lib\samba\printers
        password:
netname: home
        remark: INFREIGHT Samba
        path:   C:\home\
        password:
netname: dev
        remark: DEVenv
        path:   C:\home\sambauser\dev\
        password:
netname: notes
        remark: CheckIT
        path:   C:\mnt\notes\
        password:
netname: IPC$
        remark: IPC Service (DEVSM)
        path:   C:\tmp
        password:
        
        
rpcclient $> netsharegetinfo notes

netname: notes
        remark: CheckIT
        path:   C:\mnt\notes\
        password:
        type:   0x0
        perms:  0
        max_uses:       -1
        num_uses:       1
revision: 1
type: 0x8004: SEC_DESC_DACL_PRESENT SEC_DESC_SELF_RELATIVE 
DACL
        ACL     Num ACEs:       1       revision:       2
        ---
        ACE
                type: ACCESS ALLOWED (0) flags: 0x00 
                Specific bits: 0x1ff
                Permissions: 0x101f01ff: Generic all access SYNCHRONIZE_ACCESS WRITE_OWNER_ACCESS WRITE_DAC_ACCESS READ_CONTROL_ACCESS DELETE_ACCESS 
                SID: S-1-1-0
```

**RPCclient \- User Enumeration \+ Group** enumdomusers

```sh
rpcclient $> enumdomusers

user:[mrb3n] rid:[0x3e8]
user:[cry0l1t3] rid:[0x3e9]
```

queryuser (rid)

```sh
rpcclient $> queryuser 0x3e9

        User Name   :   cry0l1t3
        Full Name   :   cry0l1t3
        Home Drive  :   \\devsmb\cry0l1t3
        Dir Drive   :
        Profile Path:   \\devsmb\cry0l1t3\profile
        Logon Script:
        Description :
        Workstations:
        Comment     :
        Remote Dial :
        Logon Time               :      Do, 01 Jan 1970 01:00:00 CET
        Logoff Time              :      Mi, 06 Feb 2036 16:06:39 CET
        Kickoff Time             :      Mi, 06 Feb 2036 16:06:39 CET
        Password last set Time   :      Mi, 22 Sep 2021 17:50:56 CEST
        Password can change Time :      Mi, 22 Sep 2021 17:50:56 CEST
        Password must change Time:      Do, 14 Sep 30828 04:48:05 CEST
        unknown_2[0..31]...
        user_rid :      0x3e9
        group_rid:      0x201
        acb_info :      0x00000014
        fields_present: 0x00ffffff
        logon_divs:     168
        bad_password_count:     0x00000000
        logon_count:    0x00000000
        padding1[0..7]...
        logon_hrs[0..21]...
```

querygroup (rid)

```sh
rpcclient $> querygroup 0x201

        Group Name:     None
        Description:    Ordinary Users
        Group Attribute:7
        Num Members:2
```

- sometimes we do not have full perms to all commands, though queryuser (RID) is based on the RID  
- we can abuse this functionality to brute force RIDs

**Brute Forcing User RIDs**

```sh
for i in $(seq 500 1100);do rpcclient -N -U "" 10.129.14.128 -c "queryuser 0x$(printf '%x\n' $i)" | grep "User Name\|user_rid\|group_rid" && echo "";done

        User Name   :   sambauser
        user_rid :      0x1f5
        group_rid:      0x201
        
        User Name   :   mrb3n
        user_rid :      0x3e8
        group_rid:      0x201
        
        User Name   :   cry0l1t3
        user_rid :      0x3e9
        group_rid:      0x201
```

- we can also use a Python script from Impacket to do this  
- ^ `samrdump.py`

**Impacket \- samrdump.py**

```sh
samrdump.py 10.129.14.128

Impacket v0.9.22 - Copyright 2020 SecureAuth Corporation

[*] Retrieving endpoint list from 10.129.14.128
Found domain(s):
 . DEVSMB
 . Builtin
[*] Looking up users in domain DEVSMB
Found user: mrb3n, uid = 1000
Found user: cry0l1t3, uid = 1001
mrb3n (1000)/FullName: 
mrb3n (1000)/UserComment: 
mrb3n (1000)/PrimaryGroupId: 513
mrb3n (1000)/BadPasswordCount: 0
mrb3n (1000)/LogonCount: 0
mrb3n (1000)/PasswordLastSet: 2021-09-22 17:47:59
mrb3n (1000)/PasswordDoesNotExpire: False
mrb3n (1000)/AccountIsDisabled: False
mrb3n (1000)/ScriptPath: 
cry0l1t3 (1001)/FullName: cry0l1t3
cry0l1t3 (1001)/UserComment: 
cry0l1t3 (1001)/PrimaryGroupId: 513
cry0l1t3 (1001)/BadPasswordCount: 0
cry0l1t3 (1001)/LogonCount: 0
cry0l1t3 (1001)/PasswordLastSet: 2021-09-22 17:50:56
cry0l1t3 (1001)/PasswordDoesNotExpire: False
cry0l1t3 (1001)/AccountIsDisabled: False
cry0l1t3 (1001)/ScriptPath: 
[*] Received 2 entries.
```

The info obtained with `rpcclient` can be obtained with other tools, such as `SMBmap` and `NetExec`.

**SMBmap**

```sh
smbmap -H 10.129.14.128

[+] Finding open SMB ports....
[+] User SMB session established on 10.129.14.128...
[+] IP: 10.129.14.128:445       Name: 10.129.14.128                                     
        Disk                                                    Permissions     Comment
        ----                                                    -----------     -------
        print$                                                  NO ACCESS       Printer Drivers
        home                                                    NO ACCESS       INFREIGHT Samba
        dev                                                     NO ACCESS       DEVenv
        notes                                                   NO ACCESS       CheckIT
        IPC$                                                    NO ACCESS       IPC Service (DEVSM)
```

- `-H` denotes the Host that will be targeted (hostname or IP)

**NetExec**

```sh
nxc smb 10.129.14.128 --shares -u '' -p ''
```

- pwnbox has an alias for netexec, see below:

```sh
crackmapexec smb 10.129.14.128 --shares -u '' -p ''

SMB         10.129.14.128   445    DEVSMB           [*] Windows 6.1 Build 0 (name:DEVSMB) (domain:) (signing:False) (SMBv1:False)
SMB         10.129.14.128   445    DEVSMB           [+] \: 
SMB         10.129.14.128   445    DEVSMB           [+] Enumerated shares
SMB         10.129.14.128   445    DEVSMB           Share           Permissions     Remark
SMB         10.129.14.128   445    DEVSMB           -----           -----------     ------
SMB         10.129.14.128   445    DEVSMB           print$                          Printer Drivers
SMB         10.129.14.128   445    DEVSMB           home                            INFREIGHT Samba
SMB         10.129.14.128   445    DEVSMB           dev                             DEVenv
SMB         10.129.14.128   445    DEVSMB           notes           READ,WRITE      CheckIT
SMB         10.129.14.128   445    DEVSMB           IPC$                            IPC Service (DEVSM)
```

**Enum4Linux-ng**

- based on an older tool enum4linux  
- automates lots of the queries though not all  
- returns a large amount of information

```sh
./enum4linux-ng.py 10.129.14.128 -A # work in the cloned git repo of enum4linux-ng

ENUM4LINUX - next generation

 ==========================
|    Target Information    |
 ==========================
[*] Target ........... 10.129.14.128
[*] Username ......... ''
[*] Random Username .. 'juzgtcsu'
[*] Password ......... ''
[*] Timeout .......... 5 second(s)

 =====================================
|    Service Scan on 10.129.14.128    |
 =====================================
[*] Checking LDAP
[-] Could not connect to LDAP on 389/tcp: connection refused
[*] Checking LDAPS
[-] Could not connect to LDAPS on 636/tcp: connection refused
[*] Checking SMB
[+] SMB is accessible on 445/tcp
[*] Checking SMB over NetBIOS
[+] SMB over NetBIOS is accessible on 139/tcp

 =====================================================
|    NetBIOS Names and Workgroup for 10.129.14.128    |
 =====================================================
[+] Got domain/workgroup name: DEVOPS
[+] Full NetBIOS names information:
- DEVSMB          <00> -         H <ACTIVE>  Workstation Service
- DEVSMB          <03> -         H <ACTIVE>  Messenger Service
- DEVSMB          <20> -         H <ACTIVE>  File Server Service
- ..__MSBROWSE__. <01> - <GROUP> H <ACTIVE>  Master Browser
- DEVOPS          <00> - <GROUP> H <ACTIVE>  Domain/Workgroup Name
- DEVOPS          <1d> -         H <ACTIVE>  Master Browser
- DEVOPS          <1e> - <GROUP> H <ACTIVE>  Browser Service Elections
- MAC Address = 00-00-00-00-00-00

 ==========================================
|    SMB Dialect Check on 10.129.14.128    |
 ==========================================
[*] Trying on 445/tcp
[+] Supported dialects and settings:
SMB 1.0: false
SMB 2.02: true
SMB 2.1: true
SMB 3.0: true
SMB1 only: false
Preferred dialect: SMB 3.0
SMB signing required: false

 ==========================================
|    RPC Session Check on 10.129.14.128    |
 ==========================================
[*] Check for null session
[+] Server allows session using username '', password ''
[*] Check for random user session
[+] Server allows session using username 'juzgtcsu', password ''
[H] Rerunning enumeration with user 'juzgtcsu' might give more results

 ====================================================
|    Domain Information via RPC for 10.129.14.128    |
 ====================================================
[+] Domain: DEVOPS
[+] SID: NULL SID
[+] Host is part of a workgroup (not a domain)

 ============================================================
|    Domain Information via SMB session for 10.129.14.128    |
 ============================================================
[*] Enumerating via unauthenticated SMB session on 445/tcp
[+] Found domain information via SMB
NetBIOS computer name: DEVSMB
NetBIOS domain name: ''
DNS domain: ''
FQDN: htb

 ================================================
|    OS Information via RPC for 10.129.14.128    |
 ================================================
[*] Enumerating via unauthenticated SMB session on 445/tcp
[+] Found OS information via SMB
[*] Enumerating via 'srvinfo'
[+] Found OS information via 'srvinfo'
[+] After merging OS information we have the following result:
OS: Windows 7, Windows Server 2008 R2
OS version: '6.1'
OS release: ''
OS build: '0'
Native OS: not supported
Native LAN manager: not supported
Platform id: '500'
Server type: '0x809a03'
Server type string: Wk Sv PrQ Unx NT SNT DEVSM

 ======================================
|    Users via RPC on 10.129.14.128    |
 ======================================
[*] Enumerating users via 'querydispinfo'
[+] Found 2 users via 'querydispinfo'
[*] Enumerating users via 'enumdomusers'
[+] Found 2 users via 'enumdomusers'
[+] After merging user results we have 2 users total:
'1000':
  username: mrb3n
  name: ''
  acb: '0x00000010'
  description: ''
'1001':
  username: cry0l1t3
  name: cry0l1t3
  acb: '0x00000014'
  description: ''

 =======================================
|    Groups via RPC on 10.129.14.128    |
 =======================================
[*] Enumerating local groups
[+] Found 0 group(s) via 'enumalsgroups domain'
[*] Enumerating builtin groups
[+] Found 0 group(s) via 'enumalsgroups builtin'
[*] Enumerating domain groups
[+] Found 0 group(s) via 'enumdomgroups'

 =======================================
|    Shares via RPC on 10.129.14.128    |
 =======================================
[*] Enumerating shares
[+] Found 5 share(s):
IPC$:
  comment: IPC Service (DEVSM)
  type: IPC
dev:
  comment: DEVenv
  type: Disk
home:
  comment: INFREIGHT Samba
  type: Disk
notes:
  comment: CheckIT
  type: Disk
print$:
  comment: Printer Drivers
  type: Disk
[*] Testing share IPC$
[-] Could not check share: STATUS_OBJECT_NAME_NOT_FOUND
[*] Testing share dev
[-] Share doesn't exist
[*] Testing share home
[+] Mapping: OK, Listing: OK
[*] Testing share notes
[+] Mapping: OK, Listing: OK
[*] Testing share print$
[+] Mapping: DENIED, Listing: N/A

 ==========================================
|    Policies via RPC for 10.129.14.128    |
 ==========================================
[*] Trying port 445/tcp
[+] Found policy:
domain_password_information:
  pw_history_length: None
  min_pw_length: 5
  min_pw_age: none
  max_pw_age: 49710 days 6 hours 21 minutes
  pw_properties:
  - DOMAIN_PASSWORD_COMPLEX: false
  - DOMAIN_PASSWORD_NO_ANON_CHANGE: false
  - DOMAIN_PASSWORD_NO_CLEAR_CHANGE: false
  - DOMAIN_PASSWORD_LOCKOUT_ADMINS: false
  - DOMAIN_PASSWORD_PASSWORD_STORE_CLEARTEXT: false
  - DOMAIN_PASSWORD_REFUSE_PASSWORD_CHANGE: false
domain_lockout_information:
  lockout_observation_window: 30 minutes
  lockout_duration: 30 minutes
  lockout_threshold: None
domain_logoff_information:
  force_logoff_time: 49710 days 6 hours 21 minutes

 ==========================================
|    Printers via RPC for 10.129.14.128    |
 ==========================================
[+] No printers returned (this is not an error)

Completed after 0.61 seconds
```

Important that we use multiple tools for enumeration, more often than not \> 2\.

- never rely only on automated tools

**Practice Questions**

What version of the SMB server is running on the target system? Submit the entire banner as the answer.

- Answer: `Samba smbd 4` Methodology:  
- target=`10.129.27.225`

```sh
sudo nmap -p139,445 $target -sV 
Starting Nmap 7.95 ( https://nmap.org ) at 2026-12-24 11:50 EST
Nmap scan report for 10.129.27.225
Host is up (0.0065s latency).

PORT    STATE SERVICE     VERSION
139/tcp open  netbios-ssn Samba smbd 4
445/tcp open  netbios-ssn Samba smbd 4
```

What is the name of the accessible share on the target?

- Answer: `sambashare` Methodology:

```sh
smbclient -N -L //$target

	Sharename       Type      Comment
	---------       ----      -------
	print$          Disk      Printer Drivers
	sambashare      Disk      InFreight SMB v3.1
	IPC$            IPC       IPC Service (InlaneFreight SMB server (Samba, Ubuntu))
SMB1 disabled -- no workgroup available
```

Connect to the discovered share and find the flag.txt file. Submit the contents as the answer.

- Answer: `HTB{o873nz4xdo873n4zo873zn4fksuhldsf}` Methodology:

```sh
smbclient //$target/sambashare
Password for [WORKGROUP\htb-ac-403728]:
Try "help" to get a list of possible commands.
smb: \> list
0:	server=10.129.27.225, share=sambashare
smb: \> ls
  .                                   D        0  Mon Nov  8 08:43:14 2021
  ..                                  D        0  Mon Nov  8 10:53:19 2021
  .profile                            H      807  Tue Feb 25 07:03:22 2020
  contents                            D        0  Mon Nov  8 08:43:45 2021
  .bash_logout                        H      220  Tue Feb 25 07:03:22 2020
  .bashrc                             H     3771  Tue Feb 25 07:03:22 2020

		5090944 blocks of size 1024. 1766016 blocks available
smb: \> ls -r
NT_STATUS_NO_SUCH_FILE listing \-r
smb: \> cd contents\
smb: \contents\> ls
  .                                   D        0  Mon Nov  8 08:43:45 2021
  ..                                  D        0  Mon Nov  8 08:43:14 2021
  flag.txt                            N       38  Mon Nov  8 08:43:45 2021

		5090944 blocks of size 1024. 1766016 blocks available
smb: \contents\> get flag.txt 
getting file \contents\flag.txt of size 38 as flag.txt (1.4 KiloBytes/sec) (average 1.4 KiloBytes/sec)
smb: \contents\> exit
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-o1kaotguu8]─[~]
└──╼ [★]$ cat flag.txt 
HTB{o873nz4xdo873n4zo873zn4fksuhldsf}
```

Find out which domain the server belongs to.

- Answer: `DEVOPS` Methodology:

```sh
rpcclient -U "" $target
Password for [WORKGROUP\]:
rpcclient $> srvinfo
	DEVSMB         Wk Sv PrQ Unx NT SNT InlaneFreight SMB server (Samba, Ubuntu)
	platform_id     :	500
	os version      :	6.1
	server type     :	0x809a03
rpcclient $> enumdomains
name:[DEVSMB] idx:[0x0]
name:[Builtin] idx:[0x1]
rpcclient $> querydominfo
Domain:		DEVOPS
Server:		DEVSMB
Comment:	InlaneFreight SMB server (Samba, Ubuntu)
Total Users:	0
Total Groups:	0
Total Aliases:	0
Sequence No:	1798131476
Force Logoff:	4294967295
Domain Server State:	0x1
Server Role:	ROLE_DOMAIN_PDC
Unknown 3:	0x1
```

Find additional information about the specific share we found previously and submit the customized version of that specific share as the answer.

- Answer: `InFreight SMB v3.1` Methodology:

```sh
rpcclient $> netsharegetinfo sambashare
netname: sambashare
	remark:	InFreight SMB v3.1
	path:	C:\home\sambauser\
	password:	
	type:	0x0
	perms:	0
	max_uses:	-1
	num_uses:	1
revision: 1
type: 0x8004: SEC_DESC_DACL_PRESENT SEC_DESC_SELF_RELATIVE 
DACL
	ACL	Num ACEs:	1	revision:	2
	---
	ACE
		type: ACCESS ALLOWED (0) flags: 0x00 
		Specific bits: 0x1ff
		Permissions: 0x1f01ff: SYNCHRONIZE_ACCESS WRITE_OWNER_ACCESS WRITE_DAC_ACCESS READ_CONTROL_ACCESS DELETE_ACCESS 
		SID: S-1-1-0

```

What is the full system path of that specific share? (format: "/directory/names")

- Answer: `/home/sambauser` Methodology:

```sh
C:\home\sambauser\ # Windows path
/home/sambauser/ # incorrect, trailing / 
/home/sambauser # correct 
```

## NFS

- Network File System  
- same purpose as SMB, though different protocol  
- used between Linux/Unix systems  
- based on the Open Network Computing Remote Procedure Call (ONC-RPC / SUN-RPC)  
- TCP/UDP 111  
- uses XDR (external data representation)  
- no authentication or authorization mechanism, shifted to RPC options and file system information  
- most common authentication is via UNIX UID/GID and group memberships

**Default Configuration**

- `/etc/exports`  
- contains a table of physical filesystems on an NFS server that is accessible by clients

```sh
cat /etc/exports 

# /etc/exports: the access control list for filesystems which may be exported
#               to NFS clients.  See exports(5).
#
# Example for NFSv2 and NFSv3:
# /srv/homes       hostname1(rw,sync,no_subtree_check) hostname2(ro,sync,no_subtree_check)
#
# Example for NFSv4:
# /srv/nfs4        gss/krb5i(rw,sync,fsid=0,crossmnt,no_subtree_check)
# /srv/nfs4/homes  gss/krb5i(rw,sync,no_subtree_check)
```

- contains examples for configuring shares Additional options below:

| Option | Description |
| :---- | :---- |
| `rw` | Read and write permissions. |
| `ro` | Read only permissions. |
| `sync` | Synchronous data transfer. (A bit slower) |
| `async` | Asynchronous data transfer. (A bit faster) |
| `secure` | Ports above 1024 will not be used. |
| `insecure` | Ports above 1024 will be used. |
| `no_subtree_check` | This option disables the checking of subdirectory trees. |
| `root_squash` | Assigns all permissions to files of root UID/GID 0 to the UID/GID of anonymous, which prevents `root` from accessing files on an NFS mount. |

**ExportFS**

```sh
# assumed root user btw
echo '/mnt/nfs 10.129.14.0/24(sync,no_subtree_check)' >> /etc/exports
systemctl restart nfs-kernel-server
exportfs

/mnt/nfs      10.129.14.0/24
```

- we have shared the molder at `/mnt/nfs` to the designated subnet `10.129.14.0/24` with the settings shown above  
- all hosts on the network will be able to mount this NFS share and see the contents

**Dangerous Settings**

| Option | Description |
| :---- | :---- |
| `rw` | Read and write permissions. |
| `insecure` | Ports above 1024 will be used. |
| `nohide` | If another file system was mounted below an exported directory, this directory is exported by its own exports entry. |
| `no_root_squash` | All files created by root are kept with the UID/GID 0\. |

## Footprinting NFS

- ports TCP 111 and 2049 are very important

**Nmap Scan for NFS (Ports 111, 2049\)**

```sh
sudo nmap $target -p111,2049 -sV -sC

PORT    STATE SERVICE VERSION
111/tcp open  rpcbind 2-4 (RPC #100000)
| rpcinfo: 
|   program version    port/proto  service
|   100000  2,3,4        111/tcp   rpcbind
|   100000  2,3,4        111/udp   rpcbind
|   100000  3,4          111/tcp6  rpcbind
|   100000  3,4          111/udp6  rpcbind
|   100003  3           2049/udp   nfs
|   100003  3           2049/udp6  nfs
|   100003  3,4         2049/tcp   nfs
|   100003  3,4         2049/tcp6  nfs
|   100005  1,2,3      41982/udp6  mountd
|   100005  1,2,3      45837/tcp   mountd
|   100005  1,2,3      47217/tcp6  mountd
|   100005  1,2,3      58830/udp   mountd
|   100021  1,3,4      39542/udp   nlockmgr
|   100021  1,3,4      44629/tcp   nlockmgr
|   100021  1,3,4      45273/tcp6  nlockmgr
|   100021  1,3,4      47524/udp6  nlockmgr
|   100227  3           2049/tcp   nfs_acl
|   100227  3           2049/tcp6  nfs_acl
|   100227  3           2049/udp   nfs_acl
|_  100227  3           2049/udp6  nfs_acl
2049/tcp open  nfs_acl 3 (RPC #100227)
MAC Address: 00:00:00:00:00:00 (VMware)
```

- rpcinfo script retrieves list of running RPC services (names, desc, ports)  
- tells us if target share is connected to the network on all required ports

**Nmap NFS Scripts**

```sh
sudo nmap --script nfs* 10.129.14.128 -sV -p111,2049

PORT     STATE SERVICE VERSION
111/tcp  open  rpcbind 2-4 (RPC #100000)
| nfs-ls: Volume /mnt/nfs
|   access: Read Lookup NoModify NoExtend NoDelete NoExecute
| PERMISSION  UID    GID    SIZE  TIME                 FILENAME
| rwxrwxrwx   65534  65534  4096  2021-09-19T15:28:17  .
| ??????????  ?      ?      ?     ?                    ..
| rw-r--r--   0      0      1872  2021-09-19T15:27:42  id_rsa
| rw-r--r--   0      0      348   2021-09-19T15:28:17  id_rsa.pub
| rw-r--r--   0      0      0     2021-09-19T15:22:30  nfs.share
|_
| nfs-showmount: 
|_  /mnt/nfs 10.129.14.0/24
| nfs-statfs: 
|   Filesystem  1K-blocks   Used       Available   Use%  Maxfilesize  Maxlink
|_  /mnt/nfs    30313412.0  8074868.0  20675664.0  29%   16.0T        32000
| rpcinfo: 
|   program version    port/proto  service
|   100000  2,3,4        111/tcp   rpcbind
|   100000  2,3,4        111/udp   rpcbind
|   100000  3,4          111/tcp6  rpcbind
|   100000  3,4          111/udp6  rpcbind
|   100003  3           2049/udp   nfs
|   100003  3           2049/udp6  nfs
|   100003  3,4         2049/tcp   nfs
|   100003  3,4         2049/tcp6  nfs
|   100005  1,2,3      41982/udp6  mountd
|   100005  1,2,3      45837/tcp   mountd
|   100005  1,2,3      47217/tcp6  mountd
|   100005  1,2,3      58830/udp   mountd
|   100021  1,3,4      39542/udp   nlockmgr
|   100021  1,3,4      44629/tcp   nlockmgr
|   100021  1,3,4      45273/tcp6  nlockmgr
|   100021  1,3,4      47524/udp6  nlockmgr
|   100227  3           2049/tcp   nfs_acl
|   100227  3           2049/tcp6  nfs_acl
|   100227  3           2049/udp   nfs_acl
|_  100227  3           2049/udp6  nfs_acl
2049/tcp open  nfs_acl 3 (RPC #100227)
MAC Address: 00:00:00:00:00:00 (VMware)
```

After discovering NFS service \-\>  mount on local machine

- we can create a new empty folder where NFS will be mounted, then navigate it like a normal directory

**Show Available NFS Shares**

```sh
showmount -e 10.129.14.128

Export list for 10.129.14.128:
/mnt/nfs 10.129.14.0/24
```

**Mounting NFS Share**

```sh
mkdir target-NFS
sudo mount -t nfs 10.129.14.128:/ ./target-NFS -o nolock
cd target-NFS
tree . # or ls -laR, dunno why they specified tree

.
└── mnt
    └── nfs
        ├── id_rsa
        ├── id_rsa.pub
        └── nfs.share

2 directories, 3 files
```

**List Contents with Usernames and Group Names**

```sh
ls -l mnt/nfs/

total 16
-rw-r--r-- 1 cry0l1t3 cry0l1t3 1872 Sep 25 00:55 cry0l1t3.priv
-rw-r--r-- 1 cry0l1t3 cry0l1t3  348 Sep 25 00:55 cry0l1t3.pub
-rw-r--r-- 1 root     root     1872 Sep 19 17:27 id_rsa
-rw-r--r-- 1 root     root      348 Sep 19 17:28 id_rsa.pub
-rw-r--r-- 1 root     root        0 Sep 19 17:22 nfs.share
```

**List Contents with UIDs & GUIDs**

```sh
ls -n mnt/nfs/

total 16
-rw-r--r-- 1 1000 1000 1872 Sep 25 00:55 cry0l1t3.priv
-rw-r--r-- 1 1000 1000  348 Sep 25 00:55 cry0l1t3.pub
-rw-r--r-- 1    0 1000 1221 Sep 19 18:21 backup.sh
-rw-r--r-- 1    0    0 1872 Sep 19 17:27 id_rsa
-rw-r--r-- 1    0    0  348 Sep 19 17:28 id_rsa.pub
-rw-r--r-- 1    0    0    0 Sep 19 17:22 nfs.share
```

- if `root_squash` is set, we can't edit the backup.sh file even if we are root

**Privesc via NFS**

- ex: if we have SSH access to system and our goal is to read from another folder that a specific user can read, we can upload a shell to the NFS share that has the SUID of that user  
- after upload, run the shell via the SSH user  
- unmount share after

**Unmount NFS**

```sh
cd ..
sudo umount ./target-NFS
```

**Practice Questions**

Enumerate the NFS service and submit the contents of the flag.txt in the "nfs" share as the answer.

- Answer: `HTB{hjglmvtkjhlkfuhgi734zthrie7rjmdze}` Methodology:  
- target=10.129.202.5

```sh
sudo nmap -p111,2049 $target -sV -sC
Starting Nmap 7.95 ( https://nmap.org ) at 2026-12-24 13:24 EST
Nmap scan report for 10.129.202.5
Host is up (0.0070s latency).

PORT     STATE SERVICE VERSION
111/tcp  open  rpcbind 2-4 (RPC #100000)
|_rpcinfo: ERROR: Script execution failed (use -d to debug)
2049/tcp open  nfs     3-4 (RPC #100003)

Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
Nmap done: 1 IP address (1 host up) scanned in 6.49 seconds
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-rkl6074sys]─[~]
└──╼ [★]$ sudo nmap -p111,2049 $target --script nfs*
Starting Nmap 7.95 ( https://nmap.org ) at 2026-12-24 13:25 EST
Nmap scan report for 10.129.202.5
Host is up (0.0076s latency).

PORT     STATE SERVICE
111/tcp  open  rpcbind
| nfs-ls: Volume /var/nfs
|   access: Read Lookup Modify Extend Delete NoExecute
| PERMISSION  UID    GID    SIZE  TIME                 FILENAME
| rwxr-xr-x   65534  65534  4096  2021-11-08T15:08:27  .
| ??????????  ?      ?      ?     ?                    ..
| rw-r--r--   65534  65534  39    2021-11-08T15:08:27  flag.txt
| 
| 
| Volume /mnt/nfsshare
|   access: Read Lookup Modify Extend Delete NoExecute
| PERMISSION  UID    GID    SIZE  TIME                 FILENAME
| rwxr-xr-x   65534  65534  4096  2021-11-08T14:06:40  .
| ??????????  ?      ?      ?     ?                    ..
| rw-r--r--   65534  65534  59    2021-11-08T14:06:40  flag.txt
|_
| nfs-showmount: 
|   /var/nfs 10.0.0.0/8
|_  /mnt/nfsshare 10.0.0.0/8
| nfs-statfs: 
|   Filesystem     1K-blocks  Used       Available  Use%  Maxfilesize  Maxlink
|   /var/nfs       5090944.0  3256144.0  1766036.0  65%   16.0T        32000
|_  /mnt/nfsshare  5090944.0  3256144.0  1766036.0  65%   16.0T        32000
2049/tcp open  nfs

Nmap done: 1 IP address (1 host up) scanned in 0.55 seconds
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-rkl6074sys]─[~]
└──╼ [★]$ showmount -e $target
Export list for 10.129.202.5:
/var/nfs      10.0.0.0/8
/mnt/nfsshare 10.0.0.0/8
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-rkl6074sys]─[~]
└──╼ [★]$ mkdir target-NFS
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-rkl6074sys]─[~]
└──╼ [★]$ sudo mount -t nfs $target:/ ./target-NFS/ -o nolock
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-rkl6074sys]─[~]
└──╼ [★]$ cd target-NFS/
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-rkl6074sys]─[~/target-NFS]
└──╼ [★]$ ls
mnt  var
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-rkl6074sys]─[~/target-NFS]
└──╼ [★]$ tree .
.
├── mnt
│   └── nfsshare
│       └── flag.txt
└── var
    └── nfs
        └── flag.txt

5 directories, 2 files
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-rkl6074sys]─[~/target-NFS]
└──╼ [★]$ cat ./var/nfs/flag.txt 
HTB{hjglmvtkjhlkfuhgi734zthrie7rjmdze}
┌─[us-academy-6]─[10.10.14.181]─[htb-ac-403728@htb-rkl6074sys]─[~/target-NFS]
└──╼ [★]$ cat ./mnt/nfsshare/flag.txt 
HTB{8o7435zhtuih7fztdrzuhdhkfjcn7ghi4357ndcthzuc7rtfghu34}

```

Enumerate the NFS service and submit the contents of the flag.txt in the "nfsshare" share as the answer.

- Answer: `HTB{8o7435zhtuih7fztdrzuhdhkfjcn7ghi4357ndcthzuc7rtfghu34}` Methodology:  
- same as above

## DNS

- we can reach web servers through domain names (hackthebox.com)  
- web servers can be assigned one or more specific IP addresses  
- DNS: computer name \-\> IP addr.

**DNS Servers**

| Server Type                  | Description                                                                                                                                                                                                                                                                                                                                                                                              |
| :--------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| DNS Root Server              | responsible for the top-level domains (TLD). requested if the name server doesn't respond, root server is the central interface between users and content on the internet (links domain and IP addresses). the ICANN coordinates the work of the root name servers. 13 root servers around the world                                                                                                     |
| Authoritative Nameserver     | hold authority for a particular zone. they only answer queries from their area of responsibility and their information is binding. if an authoritative name server cannot answer a client's query, the root name server takes over at that point. based on country, company, etc., authoritative nameservers provide answers to recursive DNS nameservers, assisting in finding the specific web servers |
| Non-authoritative Nameserver | Non-authoritative name servers are not responsible for a particular DNS zone. instead, they collect info on specific DNS zones themselves, which is done via recursive or iterative DNS querying                                                                                                                                                                                                         |
| Caching DNS Server           | these cache information from other name servers for a specified time period / amount of time. the authoritative name server determines the duration of this storage                                                                                                                                                                                                                                      |
| Forwarding Server            | perform only one function: forward DNS queries to another DNS server                                                                                                                                                                                                                                                                                                                                     |
| Resolver                     | these are not authoritative DNS servers, they instead perform name resolution locally in the computer or router                                                                                                                                                                                                                                                                                          |

- DNS is mainly unencrypted, queries can easily be intercepted and read
-  new gen: DNS over TLS or DNS over HTTPS (DoT and DoH)

**DNS Records**
- have various tasks, seen below

| DNS Record | Description |
| ---------- | ----------- |
|            |             |



