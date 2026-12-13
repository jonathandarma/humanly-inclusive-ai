create extension if not exists pgcrypto;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.accessibility_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  preferred_language text not null default 'English',
  explanation_complexity text not null default 'standard' check (explanation_complexity in ('simple','standard','technical')),
  summary_length text not null default 'standard' check (summary_length in ('brief','standard','detailed')),
  reading_friendly boolean not null default true,
  high_contrast boolean not null default false,
  large_text boolean not null default false,
  reduced_motion boolean not null default false,
  audio_output boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.workspaces (
  id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null default 'My workspace', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.workspace_members (
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','member','viewer')),
  created_at timestamptz not null default now(), primary key(workspace_id,user_id)
);
create table public.documents (
  id uuid primary key default gen_random_uuid(), owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  workspace_id uuid references public.workspaces(id) on delete set null, title text not null, file_name text not null,
  mime_type text not null, file_size bigint not null check(file_size between 0 and 10485760), storage_path text not null,
  extracted_text text, status text not null default 'uploaded' check(status in ('uploaded','processing','processed','failed')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.document_summaries (
  id uuid primary key default gen_random_uuid(), document_id uuid not null references public.documents(id) on delete cascade,
  created_by uuid not null default auth.uid() references auth.users(id) on delete cascade,
  mode text not null default 'standard' check(mode in ('brief','standard','detailed','simplified')),
  content jsonb not null, created_at timestamptz not null default now()
);
create table public.meetings (
  id uuid primary key default gen_random_uuid(), owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  workspace_id uuid references public.workspaces(id) on delete set null, title text not null, transcript text,
  storage_path text, status text not null default 'uploaded' check(status in ('uploaded','processing','processed','failed')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.meeting_summaries (
  id uuid primary key default gen_random_uuid(), meeting_id uuid not null references public.meetings(id) on delete cascade,
  created_by uuid not null default auth.uid() references auth.users(id) on delete cascade, content jsonb not null,
  created_at timestamptz not null default now()
);
create table public.tasks (
  id uuid primary key default gen_random_uuid(), owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  workspace_id uuid references public.workspaces(id) on delete set null, title text not null, description text not null default '',
  assigned_user_id uuid references auth.users(id) on delete set null, priority text not null default 'medium' check(priority in ('low','medium','high')),
  due_date date, status text not null default 'pending' check(status in ('pending','in_progress','completed','cancelled')),
  source_document_id uuid references public.documents(id) on delete set null, source_meeting_id uuid references public.meetings(id) on delete set null,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.conversations (
  id uuid primary key default gen_random_uuid(), owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null default 'New conversation', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.messages (
  id uuid primary key default gen_random_uuid(), conversation_id uuid not null references public.conversations(id) on delete cascade,
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  role text not null check(role in ('user','assistant','tool')), content text not null, agent text,
  created_at timestamptz not null default now()
);
create table public.activity_logs (
  id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  workspace_id uuid references public.workspaces(id) on delete set null, action text not null, details jsonb not null default '{}',
  created_at timestamptz not null default now()
);

create index documents_owner_created on public.documents(owner_id,created_at desc);
create index meetings_owner_created on public.meetings(owner_id,created_at desc);
create index tasks_owner_status on public.tasks(owner_id,status,created_at desc);
create index messages_conversation on public.messages(conversation_id,created_at);
create index activity_user_created on public.activity_logs(user_id,created_at desc);

create or replace function public.is_workspace_member(target uuid) returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.workspaces w where w.id=target and (w.owner_id=auth.uid() or exists(select 1 from public.workspace_members wm where wm.workspace_id=w.id and wm.user_id=auth.uid()))) $$;
create or replace function public.touch_updated_at() returns trigger language plpgsql as $$ begin new.updated_at=now(); return new; end $$;
do $$ declare t text; begin foreach t in array array['profiles','accessibility_preferences','workspaces','documents','meetings','tasks','conversations'] loop
execute format('create trigger %I_touch before update on public.%I for each row execute function public.touch_updated_at()',t,t); end loop; end $$;

alter table public.profiles enable row level security;
alter table public.accessibility_preferences enable row level security;
alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
alter table public.documents enable row level security;
alter table public.document_summaries enable row level security;
alter table public.meetings enable row level security;
alter table public.meeting_summaries enable row level security;
alter table public.tasks enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.activity_logs enable row level security;

create policy "profile self access" on public.profiles for all using(id=auth.uid()) with check(id=auth.uid());
create policy "preferences self access" on public.accessibility_preferences for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "workspace members read" on public.workspaces for select using(owner_id=auth.uid() or public.is_workspace_member(id));
create policy "workspace owners manage" on public.workspaces for all using(owner_id=auth.uid()) with check(owner_id=auth.uid());
create policy "members read own memberships" on public.workspace_members for select using(user_id=auth.uid() or public.is_workspace_member(workspace_id));
create policy "workspace owners manage membership" on public.workspace_members for all using(exists(select 1 from public.workspaces w where w.id=workspace_id and w.owner_id=auth.uid())) with check(exists(select 1 from public.workspaces w where w.id=workspace_id and w.owner_id=auth.uid()));
create policy "document owner access" on public.documents for all using(owner_id=auth.uid()) with check(owner_id=auth.uid() and (workspace_id is null or public.is_workspace_member(workspace_id)));
create policy "summary access through document" on public.document_summaries for all using(exists(select 1 from public.documents d where d.id=document_id and d.owner_id=auth.uid())) with check(created_by=auth.uid() and exists(select 1 from public.documents d where d.id=document_id and d.owner_id=auth.uid()));
create policy "meeting owner access" on public.meetings for all using(owner_id=auth.uid()) with check(owner_id=auth.uid() and (workspace_id is null or public.is_workspace_member(workspace_id)));
create policy "meeting summary access" on public.meeting_summaries for all using(exists(select 1 from public.meetings m where m.id=meeting_id and m.owner_id=auth.uid())) with check(created_by=auth.uid() and exists(select 1 from public.meetings m where m.id=meeting_id and m.owner_id=auth.uid()));
create policy "task owner access" on public.tasks for all
using(owner_id=auth.uid())
with check(owner_id=auth.uid()
  and (workspace_id is null or public.is_workspace_member(workspace_id))
  and (source_document_id is null or exists(select 1 from public.documents d where d.id=source_document_id and d.owner_id=auth.uid()))
  and (source_meeting_id is null or exists(select 1 from public.meetings m where m.id=source_meeting_id and m.owner_id=auth.uid()))
  and (assigned_user_id is null or assigned_user_id=auth.uid()
       or (workspace_id is not null and public.is_workspace_member(workspace_id)
           and exists(select 1 from public.workspace_members wm where wm.workspace_id=tasks.workspace_id and wm.user_id=tasks.assigned_user_id))));
create policy "conversation owner access" on public.conversations for all using(owner_id=auth.uid()) with check(owner_id=auth.uid());
create policy "message owner access" on public.messages for all using(owner_id=auth.uid() and exists(select 1 from public.conversations c where c.id=conversation_id and c.owner_id=auth.uid())) with check(owner_id=auth.uid() and exists(select 1 from public.conversations c where c.id=conversation_id and c.owner_id=auth.uid()));
create policy "activity owner read" on public.activity_logs for select using(user_id=auth.uid());
create policy "activity owner insert" on public.activity_logs for insert with check(user_id=auth.uid());

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('humanly-files','humanly-files',false,10485760,array['application/pdf','text/plain','text/markdown','application/vnd.openxmlformats-officedocument.wordprocessingml.document']) on conflict(id) do nothing;
create policy "private file owner access" on storage.objects for all using(bucket_id='humanly-files' and (storage.foldername(name))[1]=auth.uid()::text) with check(bucket_id='humanly-files' and (storage.foldername(name))[1]=auth.uid()::text);

-- New auth users receive a profile and preference row.
create or replace function public.on_user_created() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into public.profiles(id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'display_name',''));
insert into public.accessibility_preferences(user_id) values(new.id); return new; end $$;
create trigger auth_user_profile after insert on auth.users for each row execute function public.on_user_created();
