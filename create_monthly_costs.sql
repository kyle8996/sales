-- 校区运营 · 月底成本明细表
-- 在 Supabase Dashboard → SQL Editor 粘贴执行一次即可（可重复执行）
-- SQL Editor: https://supabase.com/dashboard/project/chasxggorljjqqmficnh/sql
--
-- 说明：
-- 1) 每月一行，按 (year, month) 唯一；前端输入后自动 upsert 保存。
-- 2) service_role key 会绕过 RLS，因此本表只开 RLS、不建 anon 策略。
-- 3) 合计不在数据库里存，前端按 11 个成本项实时相加，避免口径不一致。
-- 4) 旧表兼容：末尾 ALTER 自动补列（物业费 / 水电费 / 税费支出）；原「物业水电费」旧值
--    会并入「物业费」，旧列保留不删，避免任何数据丢失。

create table if not exists public.monthly_costs (
  id bigint generated always as identity primary key,
  year integer not null,
  month integer not null check (month between 1 and 12),
  rent numeric(14,2) not null default 0,
  property_fee numeric(14,2) not null default 0,
  utilities_fee numeric(14,2) not null default 0,
  renovation_amortization numeric(14,2) not null default 0,
  equipment_depreciation numeric(14,2) not null default 0,
  internet numeric(14,2) not null default 0,
  partner_teacher_fee numeric(14,2) not null default 0,
  marketing numeric(14,2) not null default 0,
  labor numeric(14,2) not null default 0,
  tax numeric(14,2) not null default 0,
  other numeric(14,2) not null default 0,
  updated_at timestamptz not null default now(),
  constraint monthly_costs_year_month_key unique (year, month)
);

-- 兼容旧表：补加拆分后的「物业费」「水电费」以及「税费支出」列
alter table public.monthly_costs add column if not exists property_fee numeric(14,2) not null default 0;
alter table public.monthly_costs add column if not exists utilities_fee numeric(14,2) not null default 0;
alter table public.monthly_costs add column if not exists tax numeric(14,2) not null default 0;

-- 旧列「物业水电费」若曾填过数，并入「物业费」（仅在物业费仍为 0 时，避免覆盖新填写的值）
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'monthly_costs' and column_name = 'property_utilities'
  ) then
    update public.monthly_costs
       set property_fee = property_utilities
     where property_utilities <> 0 and property_fee = 0;
  end if;
end $$;

alter table public.monthly_costs enable row level security;

create index if not exists monthly_costs_year_month_idx on public.monthly_costs (year, month);
