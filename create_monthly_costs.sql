-- 校区运营 · 月底成本明细表
-- 在 Supabase Dashboard → SQL Editor 粘贴执行一次即可
-- SQL Editor: https://supabase.com/dashboard/project/chasxggorljjqqmficnh/sql
--
-- 说明：
-- 1) 每月一行，按 (year, month) 唯一；前端输入后自动 upsert 保存。
-- 2) service_role key 会绕过 RLS，因此本表只开 RLS、不建 anon 策略。
-- 3) 合计不在数据库里存，前端按 9 个成本项实时相加，避免口径不一致。

create table if not exists public.monthly_costs (
  id bigint generated always as identity primary key,
  year integer not null,
  month integer not null check (month between 1 and 12),
  rent numeric(14,2) not null default 0,
  property_utilities numeric(14,2) not null default 0,
  renovation_amortization numeric(14,2) not null default 0,
  equipment_depreciation numeric(14,2) not null default 0,
  internet numeric(14,2) not null default 0,
  partner_teacher_fee numeric(14,2) not null default 0,
  marketing numeric(14,2) not null default 0,
  labor numeric(14,2) not null default 0,
  other numeric(14,2) not null default 0,
  updated_at timestamptz not null default now(),
  constraint monthly_costs_year_month_key unique (year, month)
);

alter table public.monthly_costs enable row level security;

create index if not exists monthly_costs_year_month_idx on public.monthly_costs (year, month);
