# A9 : Using Components with Known Vulnerabilities
## แผนการสอน ~45 นาที · ใช้ Webbook เป็นเป้า

---

## ทำไมต้องเป็น A9 (และทำไมนักเรียนมักไม่อิน)

A1–A8 นักเรียนจะ "เห็น" บั๊กได้ — SQLi เห็น `' OR 1=1`, XSS เห็น `<script>`
พอถึง A9 มันไม่มีอะไรให้ดู เพราะ **บั๊กไม่ได้อยู่ในโค้ดที่ทีมเขียนเอง**

Webbook จงใจทำให้สวยและดู "ปกติ" ที่สุด ไม่มีแบนเนอร์ ไม่มี console แฮก
ไม่มี flag โผล่หน้าแรก — ให้นักเรียนเปิดดูแล้วหาไม่เจอ นั่นคือบทเรียน

> เป้าหมายของคาบนี้ไม่ใช่ "ป๊อป shell ได้"
> แต่คือ **"ของที่คุณไม่ได้เขียน คือ attack surface ของคุณ"**

---

## เป้า: React2Shell (CVE-2025-55182)

| หัวข้อ | รายละเอียด |
|---|---|
| ชื่อเล่น | React2Shell |
| CVE | CVE-2025-55182 (+ CVE-2025-66478) |
| CVSS | **10.0** — unauthenticated RCE |
| เปิดเผย | 3 ธันวาคม 2025 โดย Meta + Vercel |
| แพ็กเกจ | `react-server-dom-webpack` / `-turbopack` / `-parcel` **19.0, 19.1.0, 19.1.1, 19.2.0** |
| Next.js ที่โดน | **15.x, 16.x** และ `14.3.0-canary.77` ขึ้นไป |
| **ไม่โดน** | Next.js 13.x, 14.x stable, Pages Router, Edge Runtime |
| แพตช์ (React) | 19.0.1 / 19.1.2 / 19.2.1 |
| แพตช์ (Next) | 15.0.5 / 15.1.9 / 15.2.6 / 15.3.6 / 15.4.8 / 15.5.7 / 16.0.7 |

### Root cause — อธิบายบนกระดานได้ใน 3 นาที

ช่องโหว่อยู่ใน **RSC Flight protocol deserializer** ฝั่ง server
เวลา Server Action ส่ง request เข้ามา ตัว parser จะเจอ string ที่ขึ้นต้นด้วย `$`
ซึ่งแปลว่า "reference ไปยัง chunk อื่น" และ reference เขียน path ซ้อนด้วย `:` ได้

```
"$1:foo:bar"   →   ไปเอา chunk 1 แล้วเดิน .foo.bar
```

ฟังก์ชัน `getOutlinedModel()` เดิน path นั้นด้วย loop ธรรมดา **ไม่เช็กว่า property
เป็นของตัวเองจริงไหม** แปลว่าใส่ `__proto__` ลงไปใน path ได้ตรงๆ:

```
"$1:__proto__:then"   →   แตะ Object.prototype
```

เมื่อ pollute `Object.prototype` ได้ ตัว `requireModule()` ที่ resolve client
reference ก็หยิบค่าที่ถูก pollute มาใช้ต่อ เพราะมันก็ไม่เช็ก own-property เหมือนกัน
สุดท้ายไหลไปถึง `child_process`

**แพตช์คือสองบรรทัด** — เอาไปขึ้นสไลด์ได้เลย ทรงพลังมาก:

```diff
  export function requireModule(metadata) {
    const moduleExports = parcelRequire(metadata[ID]);
-   return moduleExports[metadata[NAME]];
+   if (hasOwnProperty.call(moduleExports, metadata[NAME])) {
+     return moduleExports[metadata[NAME]];
+   }
+   return undefined;
  }
```

Trigger ฝั่ง network: `POST` + header `Next-Action:` + body `multipart/form-data`
ที่มี `__proto__` อยู่ใน field — **ไม่ต้อง login ไม่ต้องมี session**

### ข้อควรรู้: แอปต้องมี Server Action อย่างน้อยหนึ่งตัว

บทความหลายเจ้าสรุปว่า "create-next-app เปล่าๆ ก็โดน" ซึ่งทำให้เข้าใจผิดได้
ของจริงคือ Next จะ wire ตัว action handler เข้าไปใน build **ก็ต่อเมื่อมี
`"use server"` อย่างน้อยหนึ่งอัน** ถ้าไม่มีเลย header `Next-Action` จะถูกเมิน
แล้ว request ตกไปที่ page rendering ธรรมดา — เส้นทาง deserialization
ไม่เคยถูกเรียก ยิง payload ยังไงก็ไม่เข้า

วิธีเช็กจากภายนอกว่า handler ทำงานจริงไหม ดูที่ **content-type ของ response**
ไม่ใช่ status code:

| response | แปลว่า |
|---|---|
| `Content-Type: text/html` | handler ไม่ทำงาน — request ตกไปที่ page ธรรมดา |
| `Content-Type: text/x-component` | handler ทำงาน — นี่คือเส้นทางที่มีช่องโหว่ |

HTTP 200 ไม่ได้แปลว่าอะไรเลย เพราะเสิร์ฟหน้าเว็บปกติก็ 200 เหมือนกัน
`lab/fingerprint.sh` เช็กให้ตรงจุดนี้แล้ว

Webbook มี Server Action ตัวเดียวคือฟอร์มสมัครจดหมายข่าวที่หน้าแรก
(`app/actions.js`) ซึ่งเป็นของที่ร้านหนังสือมีอยู่แล้วตามปกติ ไม่มีอะไรน่าสงสัย
— และนั่นคือประเด็น: **ฟอร์มธรรมดาที่สุดหนึ่งฟอร์ม ก็พอเปิดทางให้ CVSS 10.0 แล้ว**

---

## เดินคาบ

### ช่วงที่ 1 — "หาบั๊กในเว็บนี้ให้หน่อย" (10 นาที)

เปิด <http://localhost:8080> ให้นักเรียนลองหาเอง อย่าเพิ่งบอกอะไร
ปล่อยให้ลอง XSS ช่อง search, ลองแก้ query string, เปิด DevTools

**นักเรียนจะหาไม่เจอ** เพราะแอปนี้เขียนมาสะอาด ไม่มี A1–A8 ให้เล่น
ให้เขาหงุดหงิดสัก 10 นาทีก่อน — ความหงุดหงิดนั้นคือ setup ของบทเรียน

### ช่วงที่ 2 — black-box recon (5 นาที)

```bash
bash lab/fingerprint.sh
```

ชี้ให้ดูว่าได้อะไรจากภายนอกบ้าง:

- header `x-nextjs-cache`, `Vary: RSC` → **รู้ว่าเป็น Next.js**
- `self.__next_f` ใน HTML → **รู้ว่าเป็น App Router + RSC**
- `POST /` พร้อม header `Next-Action` ได้ 200 → **Server Action surface เปิดอยู่**
- แต่ **ไม่รู้เวอร์ชัน**

คำถามชวนคิด: *"ถ้ารู้แค่นี้ ตัดสินใจอะไรได้บ้าง?"*
คำตอบ: attacker ที่มี exploit อยู่ในมือไม่ต้องรู้เวอร์ชัน — ยิงทุกโฮสต์ที่เป็น
Next.js ก็ได้ ต้นทุนแทบเป็นศูนย์ นี่คือเหตุผลที่ CVE แบบนี้โดน mass scan
ภายในไม่กี่ชั่วโมงหลังเปิดเผย

### ช่วงที่ 3 — เวอร์ชันอยู่ที่ไหน (10 นาที)

```bash
bash lab/triage.sh
```

จุดที่ต้องเน้น:

1. `npm audit` ของ `next@15.1.0` ให้ advisory **48 รายการ** — นี่คือ noise จริง
   ที่ทีม dev เจอทุกวัน และเป็นเหตุผลว่าทำไมคนถึง "ชินชา" กับ audit
2. ในกองนั้นมีตัวเดียวที่จบเกม: `GHSA-9qr9-h5gf-34mp`
   *"Next.js is vulnerable to RCE in React flight protocol"*
3. ฝั่ง `15.1.9` ได้ **47 รายการ** — advisory ตัวนั้นหายไป

**นี่คือจุดที่ต้องหยุดแล้วเน้น:**

```
vulnerable : 48 advisories
patched    : 47 advisories
ต่างกัน     :  1
```

ขยับเวอร์ชันทีเดียว ลด advisory ได้ **ใบเดียว** — ถ้าวัดผลด้วยจำนวน
มันดูเหมือนไม่คุ้มเลย แต่ใบเดียวนั้นคือ unauthenticated RCE CVSS 10.0
ส่วนอีก 47 ใบที่เหลือคือ DoS / cache poisoning ที่ต้องมีเงื่อนไขเฉพาะ

> ถามนักเรียน: *"ถ้า KPI ของทีมคือ 'ลดจำนวน vulnerability' จะเกิดอะไรขึ้น?"*
> คำตอบ: จะไล่เก็บใบที่แพตช์ง่าย แล้วปล่อยใบที่สำคัญที่สุดไว้
> **severity ไม่ใช่จำนวน คือสิ่งที่ต้องเรียง**

ให้ลองเองด้วยมือก็ได้ ตอน `npm install` npm เตือนเองเลย:

```
npm warn deprecated next@15.1.0: This version has a security vulnerability.
Please upgrade to a patched version.
```

> **Nuance ที่ควรสอน:** `15.1.9` ปิด React2Shell จริง แต่ npm ก็ยังเตือนอยู่ดี
> เพราะมี security update รอบหลังอีก การ "แพตช์ CVE ตัวที่เป็นข่าว" ไม่เท่ากับ
> "ปลอดภัยแล้ว" — ถามนักเรียนว่าแล้วควร pin เวอร์ชันยังไง

### ช่วงที่ 4 — แล้วมันแย่แค่ไหน (10 นาที)

```bash
bash lab/blast-radius.sh
```

สคริปต์นี้ **ไม่ได้ exploit** — มันรันคำสั่งในฐานะ user เดียวกับที่ Next.js รันอยู่
เพื่อให้เห็นว่า "ถ้า RCE สำเร็จ attacker ถืออะไรอยู่แล้วบ้าง"
ได้คำตอบเดียวกันโดยไม่ต้องมีอาวุธอยู่ในห้อง

**flag อยู่ที่ `/app/.env`** — อ่านได้ด้วยสิทธิ์ของ user ที่แอปรันอยู่
เพราะงั้นแค่ได้ code execution ก็พอ ไม่ต้อง escalate ต่อ ทำให้โจทย์วัดเรื่อง
CVE ตัวนี้อย่างเดียวจริงๆ ไม่มีขั้นตอนอื่นมาปน

flag อยู่ใน container ตัว **vuln เท่านั้น** ตัว patched ไม่มีอะไรให้เก็บ
เพราะฉะนั้นคำถาม "ยิงเข้า 8080 หรือ 8081" จะมีคำตอบชัดเจนไม่กำกวม

> **ก่อนสอน — flag ไม่ได้ติดมากับ `git clone`**
> `.env` อยู่ใน `.gitignore` และไม่เคยถูก commit เพราะงั้น clone มา build จะได้
> lab ที่ **ไม่มี flag** (ตั้งใจ — นักเรียนควรได้แบบนี้) build log จะบอกว่า
> `>>> LAB_FLAG is empty: building a FLAG-FREE lab`
>
> ใส่ flag ได้ 2 ทาง
> ```bash
> # A) bake เข้า image — รอด down/up แต่ต้อง build ใหม่
> cp .env.example .env && $EDITOR .env && docker compose up -d --build
>
> # B) แปะเข้า container ที่รันอยู่ — ทันที ไม่ต้อง build
> bash lab/plant-flag.sh 'DCS{...}'
> ```
> ทาง B ไฟล์อยู่ใน writable layer: รอด `restart`/`stop`+`start` แต่หายเมื่อ
> `down`, `rm` หรือ `up` ที่ recreate container — ต้องรันสคริปต์ซ้ำ
>
> เช็คก่อนเริ่มทุกรอบ
> ```bash
> docker exec -u node webbook-vuln    cat /app/.env   # ต้องเห็น flag
> docker exec -u node webbook-patched cat /app/.env   # ต้อง No such file
> ```

ชี้ให้เห็นทั้งสองด้าน:
- **ได้**: flag, source ทั้งหมด, ตำแหน่งใน network, env
- **ไม่ได้**: root, host filesystem, container อื่น ← container boundary ทำงาน
  และเป็นเหตุผลว่าทำไม production ไม่ควรรัน Next.js เป็น root

### แทรก — ฝั่ง blue team (5 นาที, คุ้มมาก)

หลังยิงสำเร็จ ให้เปิด log ของแอปตัวเองดู:

```bash
docker compose logs webbook | grep -E "digest: '[^0-9]"
```

จะเห็นแบบนี้:

```
digest: 'uid=1000(node) gid=1000(node) groups=1000(node)'
digest: 'node'
digest: '# Webbook payment reconciliation — DO NOT COMMIT\n' + ...
digest: 'DCS{sk_l1v3_s3cr3ts_...}'
```

อธิบาย: Next ปิดบัง error จากผู้ใช้ด้วยการส่งแค่ `digest` ซึ่งปกติเป็น **hash
ตัวเลขล้วน** (`434108181`) แต่ถ้า attacker ใช้ error channel ลักข้อมูลออก
ค่านั้นจะกลายเป็นข้อความ — เพราะงั้น

> **digest ที่ไม่ใช่ตัวเลข = มีคนใช้ error ขนข้อมูลออก**

บรรทัด grep เดียวนั้นเอาไปทำ detection rule ได้จริง ให้นักเรียนเห็นว่า
การ "ไม่โดน" ไม่ใช่ทางเลือกเดียว — **การรู้ตัวว่าโดน** ก็เป็นงานที่ต้องเตรียม

### ช่วงที่ 5 — สรุป (10 นาที)

เปิดสองแท็บคู่กัน :8080 กับ :8081 ให้เห็นว่า**หน้าตาเหมือนกันเป๊ะ** แล้ว `diff`
ให้ดูว่าต่างกันแค่:

```dockerfile
ARG NEXT_VERSION=15.1.0    # vs 15.1.9
```

ประเด็นปิดคาบ:

| ประเด็น | ใจความ |
|---|---|
| Inventory | ถ้าไม่รู้ว่ารันอะไรอยู่บ้าง ก็ตอบไม่ได้ว่าโดนหรือเปล่า → SBOM |
| Lockfile = ความจริง | `package.json` บอกความตั้งใจ `package-lock.json` บอกของจริง รวมถึง transitive |
| Noise | audit 37 รายการ ถ้า triage ไม่เป็น = ไม่ patch เลย → ต้องเรียง unauth RCE ก่อน |
| เวลาคือทุกอย่าง | CVSS 10.0 + unauth + framework ยอดนิยม = โดนสแกนทั้งอินเทอร์เน็ตภายในไม่กี่ ชม. |
| ไม่ใช่โค้ดคุณ | ไม่มี code review ไหนจับ React2Shell ได้ มันอยู่ใน `node_modules` |

**การบ้าน:** ให้ไปรัน `npm audit` บนโปรเจกต์จริงของตัวเอง แล้วตอบ 3 ข้อ —
มี unauth RCE ไหม / transitive หรือ direct / แพตช์ต้องขยับ major version ไหม

---

## แจก lab ให้นักเรียน

เลือกตามว่าห้องมีเน็ตไหม

| | แบบ source | แบบ USB |
|---|---|---|
| สร้าง | `bash lab/make-student-bundle.sh` | `bash lab/make-usb-bundle.sh` |
| ขนาด | 32KB | 250MB |
| นักเรียนรัน | `docker compose up -d --build` | `bash load.sh` |
| ต้องมีเน็ต | **ใช่** ดึง npm 2 tree ~4 นาที/เครื่อง | **ไม่** |

ห้องที่เน็ตช้าหรือ 30 เครื่องแชร์เส้นเดียว ตรงนี้คือจุดที่คาบพัง — ใช้ USB

```bash
bash lab/make-usb-bundle.sh      # -> dist-usb/webbook-lab-usb/
# ก็อปทั้งโฟลเดอร์ลง USB
```

นักเรียนรันคำสั่งเดียว `bash load.sh` (หรือ `powershell -ExecutionPolicy Bypass
-File load.ps1` บน Windows) มัน `docker load` ทั้งสองฝาออกจากสติ๊กแล้วสตาร์ตเลย
ไม่ต้องต่อ registry ไม่ต้อง npm

`lab/triage.sh` ยังใช้ได้ปกติ เพราะ `npm ls` / `npm audit` ถูกรันตอน build image
แล้วผลถูก bake ไว้ข้างใน — ยืนยันแล้วว่ารันแบบ offline ได้จริง เห็น
GHSA-9qr9-h5gf-34mp บนฝา vuln และเห็น 15.1.0 vs 15.1.9 ชัด

**image ที่แจกไม่มี flag** — `make-usb-bundle.sh` build จาก Dockerfile ตัวที่
strip flag step ออกแล้ว และจะไม่ยอมจบงานถ้าเช็คไม่ผ่านทุกข้อ: ไม่มี `DCS{`
`LAB_FLAG` `/app/.env` ในโฟลเดอร์, ไม่มีใน `docker history`, ไม่มีไฟล์
`/app/.env` ใน image, และไม่มี `DCS{` ใน layer tar ที่ save ออกมา

flag อยู่แค่บนเครื่องที่คุณโฮสต์ ตามเดิม

> นักเรียนยังต้องติดตั้ง Docker เอง สติ๊กช่วยไม่ได้ — และให้ก็อปโฟลเดอร์ลง
> disk ตัวเองก่อน `load.sh` เพราะ Docker ต้องมีที่แกะ 250MB

---

## หมายเหตุเรื่อง exploit

repo นี้ **ไม่มี working exploit** ให้ และเป็นความตั้งใจ

React2Shell เป็น unauthenticated RCE บน framework ที่มีคนใช้มหาศาล และ ณ วันนี้
ยังมีระบบที่ยังไม่แพตช์อยู่จำนวนมาก สคริปต์ที่รับ `--target` ได้ = เครื่องมือที่
เล็งไปที่โฮสต์ไหนก็ได้ทันที การใส่เช็ก localhost ไว้ก็แค่ลบทิ้งบรรทัดเดียว
vendor ที่วิเคราะห์ root cause เต็มๆ (Zscaler, Qualys, Datadog) ก็เลือกไม่ปล่อย
payload ด้วยเหตุผลเดียวกัน

สิ่งที่ repo นี้ให้แทน และสอน A9 ได้ครบกว่า:
- **เป้าที่มีช่องโหว่จริง** — `next@15.1.0` ของจริง ไม่ได้จำลอง
- **ฝาแฝดที่แพตช์แล้ว** ไว้เทียบ
- **ขั้นตอน detection/triage** ซึ่งคือเนื้อของ A9 จริงๆ
- **กลไกของบั๊กแบบละเอียด** + patch diff

ถ้าต้องการให้เห็น shell จริงในห้อง: PoC สาธารณะมีอยู่แล้ว หาได้จาก advisory
ตัวแลปนี้รับ exploit ได้ทันทีโดยไม่ต้องแก้อะไร — ยิงไปที่ `127.0.0.1:8080`
แต่ถ้าถามความเห็น: นักเรียนจะจำ "เวอร์ชันเดียวต่างกัน" ได้นานกว่าจำภาพ shell
และการสอนให้ triage advisory 37 ตัวเป็น มีประโยชน์กับเขามากกว่าในงานจริง

---

## อ้างอิง

- [Vercel — Summary of CVE-2025-55182](https://vercel.com/changelog/cve-2025-55182)
- [Datadog Security Labs — root cause + patch diff](https://securitylabs.datadoghq.com/articles/cve-2025-55182-react2shell-remote-code-execution-react-server-components/)
- [Google Cloud / Mandiant — exploitation in the wild](https://cloud.google.com/blog/topics/threat-intelligence/threat-actors-exploit-react2shell-cve-2025-55182)
- [Zscaler — ThreatLabz analysis](https://www.zscaler.com/blogs/security-research/react2shell-remote-code-execution-vulnerability-cve-2025-55182)
- [GHSA-9qr9-h5gf-34mp](https://github.com/advisories/GHSA-9qr9-h5gf-34mp)
- [OWASP Top 10 2017 — A9](https://owasp.org/www-project-top-ten/2017/A9_2017-Using_Components_with_Known_Vulnerabilities)
