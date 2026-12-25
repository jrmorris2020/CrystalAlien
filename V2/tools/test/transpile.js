// Turns the game's ActionScript (as decompiled / as edited) into JavaScript with ActionScript's own rules:
// missing properties read as undefined instead of crashing, "<=" is "not >", and for..in runs newest first.
const acorn=require('acorn'),{generate}=require('astring');
const id=n=>({type:'Identifier',name:n}),lit=v=>({type:'Literal',value:v}),call=(f,a)=>({type:'CallExpression',callee:id(f),arguments:a,optional:false});
let tmp=0,fnTemps=[[]];
const temp=()=>{const n='$t'+(tmp++);fnTemps[fnTemps.length-1].push(n);return n};
const chain=e=>e; // astring prints optional members as given
function pure(n){ // no side effects, so it does not matter if a skipped call never evaluates it
  if(!n)return true;switch(n.type){case 'Literal':case 'Identifier':case 'ThisExpression':return true;
    case 'MemberExpression':return pure(n.object)&&(!n.computed||pure(n.property));
    case 'BinaryExpression':case 'LogicalExpression':return pure(n.left)&&pure(n.right);
    case 'UnaryExpression':return n.operator!=='delete'&&pure(n.argument);
    case 'ConditionalExpression':return pure(n.test)&&pure(n.consequent)&&pure(n.alternate);
    case 'FunctionExpression':return true;
    case 'ObjectExpression':return n.properties.every(p=>pure(p.value));case 'ArrayExpression':return n.elements.every(pure);
    default:return false}}
const implicit=new Set();
function transform(src,file){
  src=src.replace(/^var §.*$/gm,'');
  const ast=acorn.parse(src,{ecmaVersion:2020,sourceType:'script',allowReturnOutsideFunction:true});
  const scopes=[new Set()];
  const declare=(body,params)=>{const s=new Set(params);(function w(n){if(!n||typeof n!=='object')return;if(Array.isArray(n)){n.forEach(w);return}
    if(n.type==='FunctionDeclaration'){s.add(n.id.name);return}if(n.type==='FunctionExpression')return;if(n.type==='VariableDeclarator')s.add(n.id.name);
    for(const k in n)if(k!=='type')w(n[k])})(body);return s};
  const known=n=>scopes.some(s=>s.has(n));
  scopes[0]=declare(ast.body,[]);
  const isThis=n=>n.type==='ThisExpression';
  const mem=(o,n,opt)=>({type:'MemberExpression',object:o,property:n.computed?X(n.property):n.property,computed:n.computed,optional:opt});
  const refFn=n=>({type:'ConditionalExpression',test:{type:'BinaryExpression',operator:'===',left:{type:'UnaryExpression',operator:'typeof',prefix:true,argument:n},right:lit('function')},consequent:n,alternate:id('undefined')});
  const isNull=e=>({type:'BinaryExpression',operator:'==',left:e,right:lit(null)});
  const seq=(...e)=>({type:'SequenceExpression',expressions:e});
  const setTo=(n,val)=>{ // n: member expression node, val: function(objExpr) -> assignment expression, or plain value when the object is missing
  };
  function assignMember(n,right){
    const o=n.object;
    if(isThis(o))return {type:'AssignmentExpression',operator:'=',left:mem(o,n,false),right};
    if(o.type==='Identifier')return {type:'ConditionalExpression',test:isNull(o),consequent:right,alternate:{type:'AssignmentExpression',operator:'=',left:mem(o,n,false),right}};
    const t=id(temp());
    return seq({type:'AssignmentExpression',operator:'=',left:t,right:X(o)},{type:'ConditionalExpression',test:isNull(t),consequent:right,alternate:{type:'AssignmentExpression',operator:'=',left:mem(t,n,false),right}});
  }
  function X(n){
    if(!n||typeof n.type!=='string')return n;
    switch(n.type){
      case 'MemberExpression':{
        if(isThis(n.object))return mem(n.object,n,false);
        return mem(X(n.object),n,true);}
      case 'CallExpression':{
        const a=n.arguments.map(X),ok=n.arguments.every(pure);
        if(n.callee.type==='MemberExpression'){
          const o=X(n.callee.object);
          if(ok)return {type:'CallExpression',callee:mem(o,n.callee,!isThis(n.callee.object)),arguments:a,optional:true};
          return call('$m'+(a.length<6?a.length:''),[o,n.callee.computed?X(n.callee.property):lit(n.callee.property.name),...a]);}
        if(n.callee.type==='Identifier'){if(known(n.callee.name))return {...n,arguments:a};return call('$f',[refFn(n.callee),...a]);}
        return call('$f',[X(n.callee),...a]);}
      case 'NewExpression':{
        const a=n.arguments.map(X);
        if(n.callee.type==='Identifier')return {type:'NewExpression',callee:n.callee,arguments:a};
        return call('$n',[X(n.callee),...a]);}
      case 'AssignmentExpression':{
        const r=X(n.right);
        if(n.left.type==='MemberExpression'){
          if(n.operator==='=')return assignMember(n.left,r);
          const op=n.operator.slice(0,-1),L=n.left,k=L.computed?X(L.property):L.property;
          if(isThis(L.object)&&!L.computed)return {type:'AssignmentExpression',operator:n.operator,left:mem(L.object,L,false),right:r};
          return call('$o',[X(L.object),L.computed?k:lit(L.property.name),lit(op),r]);}
        if(!known(n.left.name))implicit.add(n.left.name);
        return {...n,right:r};}
      case 'UpdateExpression':{
        const A=n.argument;
        if(A.type==='MemberExpression'){
          if(isThis(A.object)&&!A.computed)return {...n,argument:mem(A.object,A,false)};
          return call(n.prefix?'$pre':'$post',[X(A.object),A.computed?X(A.property):lit(A.property.name),lit(n.operator==='++'?1:-1)]);}
        if(!known(A.name))implicit.add(A.name);
        return n;}
      case 'UnaryExpression':{
        if(n.operator==='delete'&&n.argument.type==='MemberExpression')return call('$d',[X(n.argument.object),n.argument.computed?X(n.argument.property):lit(n.argument.property.name)]);
        if(n.operator==='typeof'&&n.argument.type==='Identifier')return n;
        return {...n,argument:X(n.argument)};}
      case 'BinaryExpression':{
        const l=X(n.left),r=X(n.right);
        if(n.operator==='<=')return {type:'UnaryExpression',operator:'!',prefix:true,argument:{type:'BinaryExpression',operator:'>',left:l,right:r}};
        if(n.operator==='>=')return {type:'UnaryExpression',operator:'!',prefix:true,argument:{type:'BinaryExpression',operator:'<',left:l,right:r}};
        return {...n,left:l,right:r};}
      case 'ForInStatement':{
        let v=n.left;
        if(v.type==='VariableDeclaration')v={type:'VariableDeclaration',kind:'var',declarations:[{type:'VariableDeclarator',id:v.declarations[0].id,init:null}]};
        else if(!known(v.name))implicit.add(v.name);
        return {type:'ForOfStatement',await:false,left:v,right:call('$keys',[X(n.right)]),body:X(n.body)};}
      case 'Identifier':case 'Literal':return n;
      case 'Property':return {...n,value:X(n.value)};
      case 'FunctionDeclaration':case 'FunctionExpression':{
        scopes.push(declare(n.body,n.params.map(p=>p.name)));fnTemps.push([]);
        const b=X(n.body),t=fnTemps.pop();scopes.pop();
        if(t.length)b.body.unshift({type:'VariableDeclaration',kind:'var',declarations:t.map(x=>({type:'VariableDeclarator',id:id(x),init:null}))});
        return {...n,body:b};}
      default:{
        const o={};for(const k in n){const v=n[k];o[k]=Array.isArray(v)?v.map(X):v&&typeof v.type==='string'?X(v):v}
        return o;}
    }
  }
  const out=X(ast);const t=fnTemps[0];fnTemps[0]=[];
  return (t.length?'var '+t.join(',')+';\n':'')+generate(out);
}
module.exports={transform,implicit};
if(require.main===module)console.log(transform(require('fs').readFileSync(process.argv[2],'utf8'),process.argv[2]));
