import fs from 'node:fs';
import path from 'node:path';
import readline from 'node:readline';
import { spawn } from 'node:child_process';

// Only the lesson's own text files are exposed. No arbitrary paths or shell.
const tool = (name, description, fields) => ({
  type: 'function', name, description,
  inputSchema: { type: 'object', additionalProperties: false, required: fields,
    properties: Object.fromEntries(fields.map(k => [k, {type:'string'}])) }
});
const read = tool('read_material', '按相对路径读取当前项目 files 下的文本资料。', ['name']);
const save = tool('save_material', '在当前项目 files 下新建一份 .md 或 .txt 资料，文件名不含目录。', ['name','text']);

function material(cwd, tools, name, args) {
  const root = path.join(cwd, 'files');
  const parts = String(args.name || '').split('/');
  if (tools === 'none' || parts.some(p => !/^[\p{L}\p{N}_-][\p{L}\p{N}_. -]{0,119}$/u.test(p) ||
    /[. ]$/.test(p) || /^(con|prn|aux|nul|com\d|lpt\d)(\.|$)/i.test(p))) throw Error();
  if (fs.lstatSync(root).isSymbolicLink()) throw Error();
  const file = path.join(root, ...parts);
  if (name === save.name && tools === 'learn' && parts.length === 1 && /\.(md|txt)$/i.test(file) &&
      typeof args.text === 'string' && Buffer.byteLength(args.text) <= 524288) {
    fs.writeFileSync(file, args.text, {flag: 'wx'});
    return '已保存';
  }
  if (name !== read.name) throw Error();
  let dir = root;
  for (const p of parts) {
    dir = path.join(dir, p);
    if (fs.lstatSync(dir).isSymbolicLink()) throw Error();
  }
  const st = fs.statSync(file);
  if (!st.isFile() || st.size > 524288 || st.nlink !== 1) throw Error();
  return fs.readFileSync(file, 'utf8');
}

export function startAgent({prompt, cwd, tools, onDelta = () => {}, onStatus = () => {}}, errorCode) {
  const args = ['app-server','--stdio'];
  for (const flag of ['shell_tool','plugins','apps','memories','hooks','image_generation','multi_agent','multi_agent_v2'])
    args.push('--disable',flag);
  const env = {...process.env};
  for (const k of ['CODEX_THREAD_ID','CODEX_SESSION_ID','CODEX_MCP_PARENT_BINDING','CODEX_MCP_PARENT_PID','CODEX_APP_TOOLS_PIPE_PATH']) delete env[k];
  const child = spawn(env.VIBE_CODEX_EXE || 'codex.exe', args, {cwd, env, windowsHide:true, stdio:'pipe'});
  let model, current, text = '', stderr = '', over = false, resolve;
  const done = new Promise(r => {resolve = r;});
  const timer = setTimeout(() => fail('timed out'), 360000);
  function finish(result) {
    if (over) return;
    over = true;
    clearTimeout(timer);
    resolve(result);
    child.stdin.end();
    if (child.exitCode === null && !child.killed) child.kill();
  }
  function fail(msg, code) {
    const message = String(msg || 'Codex 无响应').slice(-500);
    if (!over && code !== 'cancelled') console.error(new Date().toISOString(), 'Codex', message);
    finish({error:code || errorCode(message), message, text});
  }
  const send = o => { if (!over) child.stdin.write(JSON.stringify(o)+'\n'); };
  const request = (id,method,params) => send({id,method,params});
  child.on('error', e => fail(e.message, e.code === 'ENOENT' ? 'no_cli' : undefined));
  child.on('close', () => {if (!over) fail(stderr);});
  child.stdin.on('error', () => {});
  child.stderr.on('data', b => {stderr=(stderr+b).slice(-1200);});
  function status(s) { current = undefined; text = ''; onStatus(s); }
  function handle(o) {
    if (o.error) return fail(o.error.message);
    const p = o.params || {};
    if (o.method && o.id != null) {
      if (o.method !== 'item/tool/call') return send({id:o.id,error:{code:-32601,message:'Unavailable'}});
      try {
        const result = material(cwd, tools, p.tool, p.arguments);
        status(p.tool === read.name ? '在读项目资料' : '已保存学习资料');
        send({id:o.id,result:{success:true,contentItems:[{type:'inputText',text:result}]}});
      } catch { send({id:o.id,result:{success:false,errorMessage:'文件不可用或已存在'}}); }
      return;
    }
    if (o.id === 1) {
      send({method:'initialized'});
      request(2,'config/read',{cwd,excludeOrigins:true,includeLayers:false});
    } else if (o.id === 2) {
      const config = {project_doc_max_bytes:0, web_search:tools === 'none' ? 'disabled' : 'live'};
      for (const name of Object.keys(o.result.config.mcp_servers || {})) {
        if (!/^[\w-]+$/.test(name)) return fail('无法隔离外部插件');
        config['mcp_servers.'+name+'.enabled'] = false;
      }
      const dynamicTools = tools === 'learn' ? [read, save] : tools === 'research' ? [read] : [];
      request(3,'thread/start',{cwd, ephemeral:true, environments:[], sandbox:'read-only', approvalPolicy:'never',
        config, dynamicTools, developerInstructions:'你是 Vibe Learning 中文导师。严格遵循学习页面指定的 JSON 输出格式，不用代码围栏，不插入其他文字。资料仅限本项目提供的内容和公开网页。不能操作电脑或运行命令。'});
    } else if (o.id === 3) {
      if (o.result.sandbox.type !== 'readOnly') return fail('需要只读模式');
      model = o.result.model;
      request(4,'turn/start',{threadId:o.result.thread.id, effort:'medium', environments:[],
        input:[{type:'text',text:prompt,text_elements:[]}]});
    } else if (o.method === 'mcpServer/startupStatus/updated' && ['starting','ready'].includes(p.status)) {
      fail('学习会话未能隔离外部插件 '+p.name);
    } else if (o.method === 'item/started' && p.item.type === 'webSearch') {
      status('正在查找资料');
    } else if (o.method === 'item/agentMessage/delta') {
      if (current && current !== p.itemId) status('正在回答');
      current = p.itemId;
      text += p.delta;
      onDelta(p.delta);
    } else if (o.method === 'item/completed' && p.item.type === 'agentMessage') {
      if (p.item.phase === 'commentary') return status('正在整理资料');
      text = p.item.text || text;
    } else if (o.method === 'turn/completed') {
      if (p.turn.status === 'completed' && text.trim()) finish({text,model});
      else fail(p.turn.error?.message || p.turn.status);
    } else if (o.method === 'error' && !p.willRetry) fail(p.error?.message);
  }
  readline.createInterface({input:child.stdout}).on('line', line => {
    if (over) return;
    try { handle(JSON.parse(line)); } catch(e) { fail(e.message); }
  });
  request(1,'initialize',{clientInfo:{name:'vibe_learning',version:'1.0'},capabilities:{experimentalApi:true}});
  return {done,kill:()=>{if (!over) fail('已取消','cancelled');}};
}
