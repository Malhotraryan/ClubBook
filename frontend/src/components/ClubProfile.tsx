import { useEffect, useState } from "react";
import { apiFetch } from "../api";

type Entry = { name:string; description:string|null; parent_name:string|null };
type Person = { organization:string; person:string; role:string };
type Directory = {entries:Entry[]; roles:Person[]};
export function ProfileDetails({entry,roles}:{entry:Entry;roles:Person[]}) {
  const people=roles.filter(p=>p.organization===entry.name && p.role==="Club contact");
  const source=entry.name.toLowerCase().replace(/[^a-z0-9]/g,"");
  return <div className="mt-3 space-y-3">
    {entry.description && <p>{entry.description}</p>}
    {people.length>0 && <><h4 className="font-semibold">Club contacts</h4>
      <ul className="flex flex-wrap gap-2">{people.map(p=><li key={p.person} className="rounded-lg bg-blue-50 px-3 py-2 text-sm">{p.person}</li>)}</ul>
      <a className="cb-link" href={`/club-profiles/${source}.jpg`} target="_blank" rel="noreferrer">View original club profile</a></>}
  </div>;
}
export default function PortalProfile() {
  const [data,setData]=useState<Directory|null>(null);
  const [error,setError]=useState(false);
  useEffect(()=>{apiFetch("/api/directory").then(r=>r.json()).then(setData).catch(()=>setError(true));},[]);
  const name=sessionStorage.getItem("clubName") || "";
  const entry=data?.entries.find(e=>e.name.toLowerCase()===name.toLowerCase());
  return <section className="portal-profile">
    <h2 className="text-2xl font-bold">{entry?.name || name} club profile</h2>
    {entry && data ? <><p className="text-blue-700">{entry.parent_name}</p><ProfileDetails entry={entry} roles={data.roles}/></>
    : <p>{error ? "Unable to load the club profile." : data ? "Profile details have not yet been supplied for this account." : "Loading club profile…"}</p>}
  </section>;
}
