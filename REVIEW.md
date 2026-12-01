# รายงานรีวิว — Webbook A9 Lab (React2Shell)

| | |
|---|---|
| วันที่รีวิว | 1 ธันวาคม 2026 |
| ขอบเขต | `C:\Users\maomao\Desktop\React2shell` ทั้งโฟลเดอร์ |
| วิธีรีวิว | อ่านโค้ด + **รัน lab จริงทั้งชุด** + ตรวจ advisory กับแหล่งภายนอก |
| ผลสรุป | **ผ่าน — ใช้สอนได้** มีบั๊กที่ต้องแก้ก่อนใช้ 1 รายการ |

---

## สารบัญผลตรวจ

| # | ระดับ | เรื่อง | สถานะ |
|---|------|-------|-------|
| 1 | 🔴 สูง | `docker-compose.exposed.yml` ทำให้ lab เข้าถึงไม่ได้เลย | ต้องแก้ก่อนใช้ |
| 2 | 🟡 กลาง | README บอกว่ามี flag 2 ใบ แต่ของจริงมีใบเดียว | ควรแก้ |
| 3 | 🟢 ต่ำ | มี `package-lock.json` แต่ Dockerfile ไม่ได้ใช้ | ควรทำ |
| 4 | 🟢 ต่ำ | `.dockerignore` ไม่กัน `.next` | ควรทำ |

---

## ส่วนที่ตรวจแล้วถูกต้อง

### ข้ออ้างทางเทคนิคแม่นทุกข้อ

ตรวจกับ advisory จากภายนอก (Rapid7, Datadog Security Labs, Wiz, VulnCheck, Invicti):

| ข้ออ้างใน lab | ผลตรวจ |
|---|---|
| CVE-2025-55182 ชื่อ React2Shell | ✅ ถูกต้อง เปิดเผย 3 ธ.ค. 2025 |
| CVSS 10.0 unauthenticated RCE | ✅ ถูกต้อง insecure deserialization ใน React Server Components |
| `next@15.1.0` มีช่องโหว่ | ✅ ถูกต้อง กระทบ Next.js 15.x ทั้งสาย |
| `next@15.1.9` คือตัวที่ patch แล้ว | ✅ ถูกต้อง patch ของสาย 15.1.x คือ 15.1.9 พอดี |
| `GHSA-9qr9-h5gf-34mp` = CVE นี้ | ✅ ถูกต้อง ยืนยันด้วย `npm audit` ใน container |

การเลือกคู่ `15.1.0` / `15.1.9` ทำได้ดีมาก เพราะต่างกันแค่ **patch version เดียวในสายเดียวกัน**
ไม่มีตัวแปรอื่นมาปนให้นักเรียนสับสนว่าอะไรทำให้ผลต่างกัน

### differential ทำงานจริง ไม่ใช่เลขที่เขียนลอย ๆ

รัน `bash lab/triage.sh` ได้ผล:

```
=== webbook ===                    === webbook-patched ===
    next@15.1.0                        next@15.1.9
    48 distinct advisories             47 distinct advisories
    React2Shell PRESENT                React2Shell absent
    (unauthenticated RCE, CVSS 10.0)
```

`npm audit` ในคอนเทนเนอร์ยืนยันข้อความเอง:
*"Next.js is vulnerable to RCE in React flight protocol"*

สคริปต์**นับสดจาก container** ไม่ได้ hardcode เลข 48/47 ไว้ จึงไม่เพี้ยนเมื่อ advisory database เปลี่ยน
มุก *"bump เวอร์ชันเดียวลด advisory จาก 48 เหลือ 47 แต่ตัวที่หายไปคือ CVSS 10.0"*
คือจุดแข็งที่สุดของ lab นี้ และมันใช้งานได้จริง

### `probe.sh` ทำงานตรงตามเอกสารทุกขั้น

| ขั้น | ผลที่เอกสารบอก | ผลที่รันได้จริง |
|---|---|---|
| 1 | discover action id ต่อ build | ✅ `:8080 6033ede18a…` / `:8081 60a9dee999…` |
| 2 | baseline ต้อง 200 ทั้งคู่ | ✅ ทั้งคู่ 200 + `{"ok":true,"message":"Welcome aboard…"}` |
| 3 | ผิดรูป argument → 500 ทั้งคู่ | ✅ ทั้งคู่ 500 |
| 4 | property walk → 500 ทั้งคู่ | ✅ ทั้งคู่ 500 |

### จุดที่ทำได้ดีกว่า lab ทั่วไป

**เลือกไม่ใส่ exploit ที่ยิงได้จริง** แล้วเอาพื้นที่นั้นไปสอนเรื่องที่ลึกกว่า:

> *"Learning to tell 'my probe failed' from 'the target is not vulnerable' is most of
> what separates a working tester from someone spraying payloads."*

การที่ step 3-4 ล้ม**เหมือนกันทั้งสองตัว** แล้วบอกตรง ๆ ว่า "นี่คือ control ไม่ใช่ finding"
เป็นบทเรียนที่คนทดสอบจริงใช้ทุกวันแต่แทบไม่มีคอร์สไหนสอน

**ส่วน blue team ก็มีจริง** — detection rule ที่ใช้ได้:

```bash
docker compose logs webbook | grep -E "digest: '[^0-9]"
```

digest ปกติเป็นเลขล้วน (`434108181`) ถ้าไม่ใช่เลข แปลว่ามีคนใช้ error channel
ขนข้อมูลออก ซึ่งจะไปโผล่ใน log ของตัวเอง

**ความปลอดภัยคิดครบ** — bind `127.0.0.1`, ไม่ mount host directory, รันเป็น user `node`,
`pids_limit: 256`, `mem_limit: 768m`, flag ใส่แค่ build ที่พัง, `chmod 400`

**Dockerfile มีรายละเอียดที่คนทำผ่านปัญหามาแล้วเท่านั้นจะเขียน** — คอมเมนต์อธิบายว่าทำไม
ต้อง `USER node` ก่อน `npm install` (เลี่ยง layer `chown -R` 360MB) และทำไมต้อง `COPY`
แบบระบุไฟล์แทน `COPY . .` (ไม่ให้ทับ `package.json` ที่ `npm pkg set` เพิ่ง pin ไว้
ซึ่งจะทำให้ตัว patched อ้างผิดว่าเป็น 15.1.0 แบบเงียบ ๆ)

**`make-student-bundle.sh` จัดการเรื่องเฉลยรั่วได้ครบ** — ตัด `TEACHING.md` (คือ answer key),
ตัด `blast-radius.sh` (บอก path ของ flag), `awk` ตัดหัวข้อ flag ออกจาก README,
มี leak check `grep -rIn "DCS{"` พร้อม `exit 1`, ตรวจว่า `.env` ไม่ติดไป
และพูดตรง ๆ ว่าใครถือ image ก็อ่าน flag ได้ จึงให้ scored instance อยู่ที่ผู้สอน

---

## 🔴 1 · `docker-compose.exposed.yml` ทำให้ lab เข้าถึงไม่ได้เลย

**ไฟล์ที่มีไว้เพื่อให้นักเรียนเข้าถึงจากเครื่องอื่น กลับทำให้เข้าไม่ได้ทั้งหมด**

สาเหตุคือ `networks: [caged]` ที่ประกาศ `internal: true`

### หลักฐาน

วัดบน container จริง เทียบสองสถานะ (คุม variable อื่นให้เหมือนกันหมด
ทดสอบด้วย `127.0.0.1` เพื่อไม่ต้องเปิดออก network จริง):

| | caged (`internal: true`) | default bridge |
|---|---|---|
| compose ขอ (`HostConfig.PortBindings`) | `127.0.0.1:8080` ✓ | `127.0.0.1:8080` ✓ |
| docker bind จริง (`NetworkSettings.Ports`) | **`{"3000/tcp":[]}`** ❌ | `127.0.0.1:8080` ✓ |
| `docker port webbook-vuln` | ว่าง | มี |
| `docker compose ps` คอลัมน์ PORTS | `3000/tcp` (ไม่มี mapping) | `127.0.0.1:8080->3000/tcp` |
| `curl` จาก host | **HTTP 000** | HTTP 200 |
| แอป listen ข้างใน container | HTTP 200 (ปกติ) | HTTP 200 |

Docker **รับคำขอ publish port ไว้แต่ไม่สร้าง binding ให้** เมื่อ container อยู่บน
internal network — ล้มเหลวแบบเงียบ ไม่มี warning ไม่มี error

### ทำไมบั๊กนี้รอดการตรวจ

checklist ใน README มีขั้นตอนตรวจ egress:

```bash
docker compose exec webbook sh -c 'timeout 5 node -e "fetch(\"http://example.com\")…"'
```

แต่**ไม่มีขั้นตอนตรวจว่า port เข้าถึงได้** บั๊กจึงผ่าน checklist ของตัวเองไปได้
แล้วจะไปโผล่ตอนเปิดคลาสหน้างาน ซึ่งเป็นเวลาที่แย่ที่สุด

### ทางแก้ที่ทดสอบแล้วใช้ได้

ให้ `webbook` อยู่ใน caged อย่างเดียวและไม่ publish port เอง แล้วใส่ socat เป็น edge
คาบสอง network ทำหน้าที่ forward เข้าไป — ไฟล์พร้อมใช้อยู่ที่
[`docker-compose.exposed.fixed.yml`](docker-compose.exposed.fixed.yml)

```bash
docker compose -f docker-compose.yml -f docker-compose.exposed.fixed.yml up -d
```

ผลทดสอบ:

```
:8080 (vuln)    -> HTTP 200      ← เข้าถึงได้แล้ว
:8081 (patched) -> HTTP 200
egress ของ webbook -> egress blocked - good   ← ยังถูกบล็อกอยู่
```

ได้ทั้งสองคุณสมบัติที่ออกแบบไว้

### ทางเลือกถ้าไม่อยากเพิ่ม sidecar

ตัด `internal: true` ออก แล้วแก้ README ให้บอกตามจริงว่า **egress ไม่ได้ถูกบล็อก**
แล้วพึ่ง `cap_drop: ALL` + `no-new-privileges` + ngrok basic-auth + session สั้นแทน
รับได้ในทางปฏิบัติ แต่เสียคุณสมบัติที่ตั้งใจไว้ และต้องแก้เอกสารไม่ให้อ้างเกินจริง

### เพิ่มขั้นตอนนี้ลง checklist

```bash
# ตรวจว่า port เข้าถึงได้ (ขั้นที่หายไป)
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/   # ต้องได้ 200 ไม่ใช่ 000
```

---

## 🟡 2 · README บอกว่ามี flag 2 ใบ แต่ของจริงมีใบเดียว

### ของจริง

| หลักฐาน | ผล |
|---|---|
| `.env` | มีตัวแปรเดียว `LAB_FLAG=` |
| `webbook/Dockerfile` | เขียนไฟล์เดียว `/home/node/flag.txt` |
| `ls /home/node/*.txt` ใน container | 1 ไฟล์ |
| README หัวข้อ `## The flag` | เขียนถูก — *"**One**, in `DCS{...}` format"* |

### จุดที่เขียนขัดกัน

| บรรทัด | ข้อความ |
|---|---|
| README:125 | "already holds: **both flags**, the app source" |
| README:225 | "rotate **both flags** in `.env`" |
| README:240 | "docker-compose.yml  two builds of one app; **flag 2 lives here**" |
| README:242 | "Dockerfile  ARG NEXT_VERSION …; **flag 1 here**" |
| README:260 | "the **flags** live in the Docker images" |

ดูเหมือนเศษจากดีไซน์เดิมที่เคยมีสองใบ ผลเสียคือผู้สอนที่อ่านหัวข้อ Layout
จะไปหา flag ใบที่สองที่ไม่มีอยู่ และข้อความ "rotate both flags" ทำให้เข้าใจผิดว่า
ต้องเปลี่ยนค่าสองที่

**แก้:** เปลี่ยนทั้ง 5 จุดให้เป็นเอกพจน์ และแก้ Layout ให้ชี้ว่า flag เดียวมาจาก
`.env` → `ARG LAB_FLAG` → `/home/node/flag.txt`

---

## 🟢 3 · มี `package-lock.json` แต่ build ไม่ได้ใช้มันเลย

`webbook/package-lock.json` **มีอยู่จริง** และ pin ไว้ครบ:

| | |
|---|---|
| lockfileVersion | 3 |
| `next` | 15.1.0 |
| `react` / `react-dom` | 19.0.0 |
| จำนวน package | 55 |

**แต่ Dockerfile ไม่ได้ `COPY` มันเข้า image** — บรรทัดที่ 20-23 copy เฉพาะ `package.json`:

```dockerfile
COPY --chown=node:node package.json ./
RUN npm pkg set dependencies.next="$NEXT_VERSION" \
 && npm install --no-fund --no-audit \
```

ผลคือ **ทั้งสอง build resolve dependency ใหม่หมดทุกครั้งโดยไม่สนใจ lockfile**
ซึ่งน่าเป็นห่วงกว่าการไม่มี lockfile เลย เพราะไฟล์ที่อยู่ใน repo
ให้ความรู้สึกว่า build นี้ reproducible แต่จริง ๆ ไม่ใช่

ผลกระทบจริง:

- เลข **48 / 47** ที่เขียนเป็นตัวหนังสือใน README และ TEACHING.md จะเพี้ยนได้
  เมื่อ advisory database หรือ transitive dep ขยับ (`triage.sh` นับสดจึงไม่พัง
  แต่เอกสารจะไม่ตรงกับหน้าจอ)
- build วันนี้กับอีกสามเดือนอาจได้ dependency tree ไม่เหมือนกัน
- `next` / `react` ถูก pin แบบ exact ใน `package.json` อยู่แล้ว แกนหลักจึงไม่เลื่อน
  — ความเสี่ยงอยู่ที่ transitive dep เท่านั้น

**แก้:** ทำ lockfile แยกตามเวอร์ชันแล้ว `COPY` ตาม `NEXT_VERSION` + ใช้ `npm ci`

```dockerfile
ARG NEXT_VERSION=15.1.0
COPY --chown=node:node package.json package-lock.${NEXT_VERSION}.json ./
RUN cp package-lock.${NEXT_VERSION}.json package-lock.json \
 && npm ci --no-fund --no-audit
```

สร้าง lockfile ทั้งสองไฟล์ครั้งเดียวในเครื่อง:

```bash
cd webbook
npm pkg set dependencies.next=15.1.0 && npm install && cp package-lock.json package-lock.15.1.0.json
npm pkg set dependencies.next=15.1.9 && npm install && cp package-lock.json package-lock.15.1.9.json
npm pkg set dependencies.next=15.1.0        # คืนค่าเดิมใน package.json
```

> ใช้ lockfile เดียวร่วมกันสอง build ไม่ได้ เพราะ `npm pkg set` จะทำให้
> `package.json` ไม่ตรงกับ lockfile แล้ว `npm ci` จะ fail ทันที

---

## 🟢 4 · `.dockerignore` ไม่กัน `.next`

```
**/node_modules
**/dist
**/.git
```

ไม่มี `.next` ทั้งที่ `webbook/.next` มีอยู่บนเครื่องจากการ `npm run build` ในเครื่อง
Dockerfile ใช้ `COPY` แบบระบุไฟล์จึงไม่ได้ copy เข้าไป แต่ **build context
ยังถูกส่งไปทั้งก้อน** ทำให้ build ช้าขึ้นเปล่า ๆ

**แก้:** เพิ่ม `**/.next` ลง `.dockerignore`

---

## สิ่งที่ยังไม่ได้ตรวจ

เพื่อความโปร่งใส — ส่วนเหล่านี้ไม่ได้ทดสอบ:

- **ไม่ได้รัน exploit จริง** repo ไม่มี PoC มาให้ (ซึ่งเป็นการตัดสินใจที่ถูกต้อง)
  จึงยืนยันได้แค่ว่า Server Action handler เข้าถึงได้และ advisory ระบุว่าเวอร์ชันนี้พัง
  **ยังไม่ได้ยืนยันด้วยตาว่า RCE ลงจริงบน :8080 และล้มจริงบน :8081**
  → ควรทดสอบด้วย PoC ของตัวเองหนึ่งรอบก่อนวันสอน
- **ไม่ได้ทดสอบ `docker-compose.exposed.yml` แบบ bind `0.0.0.0` จริง** เพื่อไม่ให้
  เปิด unauthenticated RCE ออก network ระหว่างรีวิว ใช้ `127.0.0.1` แทนและคุม
  variable อื่นให้เหมือนเดิมทั้งหมด ซึ่งเพียงพอต่อการสรุปสาเหตุ
- **ไม่ได้อ่าน `TEACHING.md` ทั้งไฟล์** (18 KB) อ่านเฉพาะส่วนที่เกี่ยวกับ
  ข้อค้นพบด้านบน
- **ไม่ได้ตรวจเนื้อหาแอป** (`app/`, `components/`, `lib/`) ว่ามีช่องโหว่
  A1-A8 ปนอยู่จริงหรือไม่ตามที่ README อ้างว่า "no A1–A8 bugs to chew on"

---

## สรุป

Lab นี้**ผ่าน** และเอาไปสอน A9 ได้ โครงเรื่อง 5 Act แน่น มุก 48→47 เป็นของจริง
และการเลือกไม่แจก exploit แล้วเอาเวลาไปสอนการแยก "probe พลาด" กับ "เป้าไม่พัง"
คือสิ่งที่ทำให้มันดีกว่า lab ทั่วไป

**ก่อนขึ้นคลาส ทำ 2 อย่าง:**

1. ถ้าจะให้นักเรียนต่อเข้ามาจากเครื่องอื่น → สลับไปใช้
   `docker-compose.exposed.fixed.yml` (ถ้าทุกคนรันบนเครื่องตัวเองก็ไม่ต้องแตะ)
2. แก้ "both flags" ใน README 5 จุด

**ควรทำถ้ามีเวลา:** ยิง PoC ของตัวเองหนึ่งรอบเพื่อยืนยัน differential ด้วยตา
และทำให้ build ใช้ lockfile จริง (ข้อ 3)
