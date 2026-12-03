-- 校区运营 · 在读人数变化表
-- 在 Supabase Dashboard → SQL Editor 粘贴执行一次即可（可重复执行）
-- SQL Editor: https://supabase.com/dashboard/project/chasxggorljjqqmficnh/sql
--
-- 说明：
-- 1) 每年每月一行，按 (year, month) 唯一；前端表格里改完数字自动 upsert 保存。
-- 2) 表结构为固定「年份 × 1–12 月」矩阵，目前前端只列 2026 / 2027 两年，
--    后续要加年份只需改前端 ENROLL_YEARS，本表无需改动。
-- 3) service_role key 会绕过 RLS，因此本表只开 RLS、不建 anon 策略。
-- 4) 未建表时前端会显示红色提示，且修改只在当前页面有效（不会写入云端）。

create table if not exists public.enrollment_counts (
  id bigint generated always as identity primary key,
  year integer not null,
  month integer not null check (month between 1 and 12),
  headcount numeric(12,2) not null default 0,
  updated_at timestamptz not null default now(),
  constraint enrollment_counts_year_month_key unique (year, month)
);

alter table public.enrollment_counts enable row level security;

create index if not exists enrollment_counts_year_month_idx on public.enrollment_counts (year, month);
