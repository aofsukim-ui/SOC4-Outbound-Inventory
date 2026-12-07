-- ตารางแยกสำหรับ SOC4 OB Inventory ไม่แตะตาราง PDA เดิม
create extension if not exists pgcrypto;
create table if not exists public.ob_items(id uuid primary key default gen_random_uuid(),asset_code text,name_en text not null,name_th text not null,item_type text not null check(item_type in('consumable','returnable')),unit text not null default 'ชิ้น',stock_qty integer not null default 0 check(stock_qty>=0),min_qty integer not null default 0 check(min_qty>=0),active boolean not null default true,created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create unique index if not exists ob_items_code_unique on public.ob_items(asset_code) where asset_code is not null and asset_code<>'';
create table if not exists public.ob_transactions(id uuid primary key default gen_random_uuid(),item_id uuid not null references public.ob_items(id),action text not null check(action in('issue','receive','borrow','return')),qty integer not null check(qty>0),staff_name text not null,note text,created_at timestamptz not null default now());
create table if not exists public.ob_loans(id uuid primary key default gen_random_uuid(),item_id uuid not null references public.ob_items(id),staff_name text not null,qty integer not null check(qty>0),due_date date,borrowed_at timestamptz not null default now(),returned_at timestamptz,returned_by text);
create or replace function public.ob_record_movement(p_item_id uuid,p_action text,p_qty integer,p_staff_name text,p_note text default null,p_due_date date default null) returns void language plpgsql security definer set search_path=public as $$
declare i ob_items%rowtype;
begin
 if p_qty is null or p_qty<=0 then raise exception 'จำนวนต้องมากกว่า 0'; end if;
 select * into i from ob_items where id=p_item_id and active for update;
 if not found then raise exception 'ไม่พบสินค้า'; end if;
 if p_action='issue' and i.item_type<>'consumable' then raise exception 'รายการนี้ไม่ใช่วัสดุเบิกตัดสต็อก'; end if;
 if p_action='borrow' and i.item_type<>'returnable' then raise exception 'รายการนี้ไม่ใช่อุปกรณ์ยืมคืน'; end if;
 if p_action in('issue','borrow') and i.stock_qty<p_qty then raise exception 'จำนวนคงเหลือไม่เพียงพอ'; end if;
 if p_action not in('issue','receive','borrow') then raise exception 'ประเภทรายการไม่ถูกต้อง'; end if;
 update ob_items set stock_qty=case when p_action='receive' then stock_qty+p_qty else stock_qty-p_qty end,updated_at=now() where id=p_item_id;
 insert into ob_transactions(item_id,action,qty,staff_name,note) values(p_item_id,p_action,p_qty,coalesce(nullif(trim(p_staff_name),''),'ไม่ระบุ'),p_note);
 if p_action='borrow' then insert into ob_loans(item_id,staff_name,qty,due_date) values(p_item_id,p_staff_name,p_qty,p_due_date); end if;
end $$;
create or replace function public.ob_return_loan(p_loan_id uuid,p_staff_name text default 'ผู้รับคืน') returns void language plpgsql security definer set search_path=public as $$
declare l ob_loans%rowtype;
begin
 select * into l from ob_loans where id=p_loan_id and returned_at is null for update;
 if not found then raise exception 'ไม่พบรายการยืม หรือคืนแล้ว'; end if;
 update ob_loans set returned_at=now(),returned_by=p_staff_name where id=p_loan_id;
 update ob_items set stock_qty=stock_qty+l.qty,updated_at=now() where id=l.item_id;
 insert into ob_transactions(item_id,action,qty,staff_name,note) values(l.item_id,'return',l.qty,p_staff_name,'คืนอุปกรณ์');
end $$;
alter table ob_items enable row level security;alter table ob_transactions enable row level security;alter table ob_loans enable row level security;
create policy "ob_items_auth_all" on ob_items for all to authenticated using(true) with check(true);
create policy "ob_transactions_auth_read" on ob_transactions for select to authenticated using(true);
create policy "ob_loans_auth_read" on ob_loans for select to authenticated using(true);
grant select,insert,update,delete on ob_items to authenticated;grant select on ob_transactions,ob_loans to authenticated;
grant execute on function ob_record_movement(uuid,text,integer,text,text,date) to authenticated;
grant execute on function ob_return_loan(uuid,text) to authenticated;
