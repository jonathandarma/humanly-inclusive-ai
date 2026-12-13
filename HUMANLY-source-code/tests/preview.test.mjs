import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import vm from 'node:vm';

const html=readFileSync(new URL('../index.html',import.meta.url),'utf8');
const source=html.match(/<script>([\s\S]*?)<\/script>/)?.[1];
assert.ok(source,'inline app script exists');

function appContext(name='Preview User'){
 const storage=new Map();
 const document={body:{className:''},getElementById:()=>({value:name}),querySelector:()=>null,querySelectorAll:()=>[]};
 const app={innerHTML:''};
 const context=vm.createContext({app,document,window:{},localStorage:{getItem:key=>storage.get(key)||null,setItem:(key,value)=>storage.set(key,value)},crypto:{randomUUID:()=> 'test-task-id'},prompt:()=>null});
 new vm.Script(source,{filename:'index.html'}).runInContext(context);
 return {context,storage,document,app};
}

test('landing page explains the product and enters the local preview flow',()=>{
 const {context,app}=appContext();
 assert.match(app.innerHTML,/Make collaboration more human/);
 assert.match(app.innerHTML,/Get started/);
 vm.runInContext('state.showLogin=true;render()',context);
 assert.match(app.innerHTML,/Open local preview/);
});

test('workspace navigation and task status updates render',()=>{
 const {context,app,storage}=appContext();
 vm.runInContext('signIn()',context);
 vm.runInContext("state.tasks.push({id:'one',title:'Review notes',status:'pending',date:new Date().toISOString()});setPage('Tasks')",context);
 assert.match(app.innerHTML,/Review notes/);
 vm.runInContext("setStatus('one','completed')",context);
 assert.equal(vm.runInContext("state.tasks[0].status",context),'completed');
 assert.ok(storage.has('humanly-state'));
});

test('accessibility preferences affect the preview and persist',()=>{
 const {context,app,document}=appContext();
 vm.runInContext('signIn()',context);
 vm.runInContext("setPage('Accessibility');pref('high',true);pref('motion',true);pref('reading',false);pref('length','brief')",context);
 assert.match(app.innerHTML,/Reduced motion/);
 assert.match(document.body.className,/contrast/);
 assert.match(document.body.className,/reduce-motion/);
 assert.doesNotMatch(document.body.className,/reading-friendly/);
 assert.match(app.innerHTML,/value="brief" selected/);
});

test('AI absence is disclosed instead of generating a pretend result',()=>{
 const {context,app,document}=appContext();
 document.querySelector=()=>({value:'A source passage to summarize.'});
 vm.runInContext('signIn()',context);
 vm.runInContext("setPage('Documents');analyze('document')",context);
 assert.match(app.innerHTML,/AI is not configured/);
 assert.equal(vm.runInContext('state.result',context),'');
});

test('MCP source includes user token verification, host checks, and approval-gated mutations',()=>{
 const mcp=readFileSync(new URL('../mcp-server/src/index.ts',import.meta.url),'utf8');
 for(const tool of ['list_documents','get_document','search_document','summarize_document','list_meetings','get_meeting','summarize_meeting','extract_meeting_actions','list_tasks','get_task','create_task_draft','update_task_status','get_user_preferences','adapt_content','generate_accessible_summary','get_workspace_overview','get_recent_activities'])assert.ok(mcp.includes(`'${tool}'`),`missing MCP tool ${tool}`);
 assert.match(mcp,/identity\.auth\.getUser\(accessToken\)/);
 assert.match(mcp,/allowedHosts\.has\(host\)/);
 assert.match(mcp,/server\.registerTool\(name/);
 assert.match(mcp,/const outputSchema=\{ok:z\.boolean\(\),data:z\.unknown\(\)\.optional\(\)/);
 assert.match(mcp,/if\(!args\.approved\)/);
});

test('migration has RLS and prevents tasks referencing unowned sources',()=>{
 const sql=readFileSync(new URL('../supabase/migrations/0001_humanly.sql',import.meta.url),'utf8');
 for(const table of ['profiles','accessibility_preferences','documents','document_summaries','meetings','meeting_summaries','tasks','conversations','messages','activity_logs'])assert.match(sql,new RegExp(`alter table public\\.${table} enable row level security`));
 assert.match(sql,/source_document_id is null or exists\(select 1 from public\.documents/);
 assert.match(sql,/source_meeting_id is null or exists\(select 1 from public\.meetings/);
 assert.match(sql,/w\.owner_id=auth\.uid\(\) or exists\(select 1 from public\.workspace_members/);
 assert.match(sql,/workspace_id is null or public\.is_workspace_member\(workspace_id\)/);
});
