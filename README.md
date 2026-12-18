SOC4 Outbound Management 2027
เว็บไซต์รวม 4 โมดูล:
Outbound Inventory (ระบบเดิม)
Timestamp OB 2027
SOCW FTE & OT & Shift
[SOCW] Dashboard Daily Report
สิ่งที่ต้องทำก่อนเปิดใช้งาน
1) เก็บระบบ Inventory เดิม
ดาวน์โหลดไฟล์เดิมจาก repository `SOC4-Outbound-Inventory` แล้วนำมาใส่ในโฟลเดอร์ `inventory/` โดยคงชื่อไฟล์เดิม:
`index.html`
`app.js`
`styles.css`
ห้ามเขียนทับ `inventory/schema.sql` เดิมหรือเปลี่ยนชื่อตาราง `ob_*` เพราะระบบ Inventory เดิมใช้งานตารางเหล่านี้อยู่
2) ตั้งค่า Supabase
ใน `portal.js` ตรวจสอบ `SUPABASE_URL` และ `SUPABASE_KEY` ให้เป็น Project URL และ Publishable/anon key ของโปรเจกต์เดิมเดียวกับ Inventory
3) เพิ่มตารางใหม่
เปิด Supabase SQL Editor แล้วรัน `schema_addons.sql` หลังจาก schema เดิมของ Inventory
4) Deploy
อัปโหลดไฟล์ทั้งหมดในโฟลเดอร์นี้ไปยัง repository / Render Static Site เดิมหรือไซต์ใหม่ โดย Publish Directory เป็น `.`
หมายเหตุด้าน Login
Portal และ Inventory ใช้ Supabase project เดียวกันและอยู่บน origin เดียวกัน จึงสามารถใช้ session ที่เก็บใน browser ร่วมกันได้ แต่ควรทดสอบ login/logout ในสภาพแวดล้อมจริงก่อนเปิดให้ทีมใช้งาน
ขอบเขตเวอร์ชันเริ่มต้น
Timestamp: เพิ่ม / แก้ไข / ลบ / ค้นหา / กรองวันที่
Workforce: จัดการพนักงาน FTE และตาราง Shift/OT รายวัน
Daily Report: บันทึกยอด Outbound, On-time, Late, คำนวณ On-time % และส่งออก CSV
Inventory: ใช้โค้ดเดิมที่ย้ายเข้า `inventory/` โดยไม่เปลี่ยน schema เดิม
ก่อน Production
นโยบาย RLS ใน `schema_addons.sql` เป็นนโยบายเริ่มต้นสำหรับผู้ใช้ที่ login แล้วทุกคนแก้ไขได้ ควรเพิ่มระบบ role (Admin / Supervisor / Viewer) และจำกัดสิทธิ์ก่อนใช้งานจริงในวงกว้าง
