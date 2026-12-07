# SOC4 OB Inventory
ระบบใหม่แยกจาก SOC4-PDA-Outbound รองรับ:
- วัสดุสิ้นเปลือง: เบิกแล้วตัดสต็อก
- อุปกรณ์: ยืมแล้วต้องคืนและติดตามรายการค้างคืน

## ติดตั้ง
1. สร้าง GitHub repository ใหม่ชื่อ `SOC4-OB-Inventory` (แยกจากเว็บ PDA เดิม)
2. ใน Supabase SQL Editor รันไฟล์ `schema.sql`
3. แก้ `SUPABASE_URL` และ `SUPABASE_KEY` ใน `app.js` ด้วย Project URL และ Publishable key
4. เปิด Supabase Authentication ให้ผู้ใช้งานสมัคร/เข้าสู่ระบบ
5. อัปโหลดไฟล์ทั้งหมดเข้า GitHub
6. สร้าง Render Static Site จาก repository ใหม่นี้, branch `main`, Publish Directory เป็น `.`
7. เข้าเว็บ สมัครบัญชี แล้วเริ่มใช้งาน

ตารางใช้ prefix `ob_` จึงไม่ชนกับข้อมูล PDA เดิม
