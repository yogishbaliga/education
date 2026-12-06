-- Run this once in Supabase Dashboard -> SQL Editor.
create table if not exists public.music_scores (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 120),
  score_json jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists music_scores_owner_updated_idx
  on public.music_scores (user_id, updated_at desc);

alter table public.music_scores enable row level security;

drop policy if exists "Users can read their own music scores" on public.music_scores;
create policy "Users can read their own music scores"
  on public.music_scores for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their own music scores" on public.music_scores;
create policy "Users can create their own music scores"
  on public.music_scores for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own music scores" on public.music_scores;
create policy "Users can update their own music scores"
  on public.music_scores for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete their own music scores" on public.music_scores;
create policy "Users can delete their own music scores"
  on public.music_scores for delete to authenticated
  using ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.music_scores to authenticated;

create or replace function public.set_music_scores_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_music_scores_updated_at on public.music_scores;
create trigger set_music_scores_updated_at
  before update on public.music_scores
  for each row execute function public.set_music_scores_updated_at();
