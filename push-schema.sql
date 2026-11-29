-- 明记家乡小食店 ERP · 手机后台推送订阅表
-- 用法：Supabase → SQL Editor → 粘贴运行（可重复运行，重跑不会放宽权限）。
-- 这份只建表；谁能读写（只能动自己邮箱的订阅）由 store-lock.sql 负责。
-- 新建表后一定要再跑一次 store-lock.sql，否则这张表开了行级安全却没有规则，谁都读写不了（这是安全的默认，不是故障）。
create table if not exists public.erp_push_subs (
  endpoint    text primary key,
  sub         jsonb not null,
  email       text,
  role        text,
  updated_at  timestamptz not null default now()
);
alter table public.erp_push_subs enable row level security;
-- 清掉早期版本留下的「任何登录的人都能读写」宽松规则（如果还在的话）。已经装好的严格规则不受影响。
drop policy if exists "erp_push_subs authed" on public.erp_push_subs;
