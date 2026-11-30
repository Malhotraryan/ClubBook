import { ProfileDetails } from "../components/ClubProfile";
import { Link, useSearchParams } from "react-router-dom";
import { useEffect, useRef, useState } from "react";
import { apiFetch } from "../api";
type Entry = {name:string; kind:string; parent_name:string|null; description:string|null};
type Role = {organization:string; person:string; role:string};
export default function Directory() {
  const [params] = useSearchParams();
  const clubsOnly = params.get("view") === "clubs";
  const [events,setEvents] = useState<{id:string;title:string;clubName:string;date:string}[]>([]);
  const [eventsError,setEventsError] = useState(false);
  useEffect(()=>{apiFetch("/api/events").then(r=>r.json()).then(setEvents).catch(()=>setEventsError(true));},[]);
  const [data,setData]=useState<{entries:Entry[];roles:Role[]}|null>(null);
  const [error,setError]=useState("");
  const [search,setSearch]=useState("");
  useEffect(()=>{apiFetch("/api/directory").then(r=>r.json()).then(setData).catch(e=>setError(e.message));},[]);
  const [selected,setSelected] = useState("");
  const dialog = useRef<HTMLDialogElement>(null);
  useEffect(()=>{if(selected && !dialog.current?.open) dialog.current?.showModal();},[selected]);
  const members = (name:string)=>(data?.entries ?? []).filter(e=>e.kind==="Club or group" && e.parent_name===name);
  const popup = data && (      <dialog ref={dialog} aria-labelledby="council-title" onClose={()=>setSelected("")} className="m-auto w-[min(92vw,680px)] max-h-[85vh] overflow-auto rounded-2xl bg-white p-6 text-slate-900 backdrop:bg-slate-900/60">
        <header className="flex items-center justify-between gap-3"><h2 id="council-title" className="text-2xl font-bold">{selected}</h2><button className="text-blue-700 font-semibold" onClick={()=>dialog.current?.close()}>Close</button></header>
        <p className="my-3">{members(selected).length} clubs</p>
        {data.roles.filter(r=>r.organization===selected).map(r=><p key={r.person} className="text-sm">{r.role} · {r.person}</p>)}
        <div className="mt-4">{members(selected).map(c=><details key={selected+c.name} className="border-t border-slate-200 py-3"><summary className="cursor-pointer font-semibold">{c.name}</summary>
          <ProfileDetails entry={c} roles={data.roles} />
          <h3 className="mt-2 font-semibold">Published events</h3>
          {eventsError ? <p>Events could not be loaded.</p> : events.some(e=>e.clubName.toLowerCase()===c.name.toLowerCase()) ? events.filter(e=>e.clubName.toLowerCase()===c.name.toLowerCase()).map(e=><p key={e.id}><Link to="/events">{e.title} · {e.date}</Link></p>) : <p>No published events listed.</p>}
        </details>)}</div>
      </dialog>);
  if (clubsOnly && data) {
    const councils=data.entries.filter(e=>e.kind==="Council");
    const query=search.trim().toLowerCase();
    const matches=councils.filter(c=>[c.name,...members(c.name).map(e=>e.name)].some(name=>name.toLowerCase().includes(query)));
    return <section className="catalogue"><h1>Campus clubs</h1><p className="mt-3">Select a council to explore its clubs.</p>
      <div className="directory-tools"><label>Find a club or council<input type="search" value={search} onChange={e=>setSearch(e.target.value)} /></label></div>
      <div className="grid gap-4 md:grid-cols-3">{matches.map(c=><button key={c.name} onClick={()=>setSelected(c.name)} aria-haspopup="dialog" className="council-card">
        <strong className="block text-xl">{c.name}</strong><span className="cb-link">View {members(c.name).length} clubs</span></button>)}</div>
      {!matches.length && <p>No matching clubs or councils.</p>}
      {popup}</section>;
  }
  return <section className="catalogue"><h1>{clubsOnly ? "Campus clubs" : "LNMIIT directory"}</h1><p className="mt-3">{clubsOnly ? "Browse LNMIIT clubs by name or council. Open a profile for details and published events." : "Explore student organisations and their leadership."}</p>
    <div className="directory-tools"><label>Search clubs, councils, festivals or people<input type="search" value={search} onChange={e=>setSearch(e.target.value)} /></label></div>
    {error && <p role="alert">{error}</p>}{!data && !error && <p>Loading directory…</p>}
    {data && (() => {
      const entries=data.entries.filter(e=>!clubsOnly || e.kind==="Club or group").filter(e=>[e.name,e.parent_name,e.kind,...data.roles.filter(r=>r.organization===e.name).map(r=>r.person)].join(" ").toLowerCase().includes(search.trim().toLowerCase()));
      return <><p role="status">{entries.length ? entries.length + " entries" : "No matches. Try another club, council or person."}</p>{["Council","Committee","Student government","Council grouping","Festival","Club or group"].map(kind=>{
        const group=entries.filter(e=>e.kind===kind);
        return group.length>0 && <section key={kind}><h2 className="result-title">{kind==="Club or group"?"Clubs and groups":kind}</h2><div className="grid gap-4 md:grid-cols-2">{group.map(e=>e.kind==="Council" ? <button type="button" key={e.name} aria-haspopup="dialog" onClick={()=>setSelected(e.name)} className="council-card"><strong className="block text-lg">{e.name}</strong><span>{e.parent_name}</span><span className="cb-link block">View {members(e.name).length} clubs</span></button> : <article key={e.name} className="rounded-xl bg-white border border-slate-200 p-5">
        <h3 className="font-bold text-lg">{e.name}</h3>{e.parent_name && <p className="text-blue-700">{e.parent_name}</p>}{e.kind==="Club or group" ? <ProfileDetails entry={e} roles={data.roles} /> : <>
          {e.description && <p className="mt-2">{e.description}</p>}
          {data.roles.filter(r=>r.organization===e.name).map(r=><p key={r.person+r.role} className="mt-2 text-sm">{r.role} · {r.person}</p>)}
        </>}</article>)}</div></section>;
      })}</>;
    })()}{popup}</section>;
}
