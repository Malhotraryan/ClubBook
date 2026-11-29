import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import Hero from "../components/home/Hero";
import { apiFetch } from "../api";

type CampusEvent = { id: string; title: string; date: string; startTime: string; endTime: string; venue?: string; clubName: string };
export default function Home() {
  const [events, setEvents] = useState<CampusEvent[]>([]);
  const [status, setStatus] = useState("Loading campus events…");
  useEffect(() => {
    const controller = new AbortController();
    apiFetch("/api/events", {signal:controller.signal}).then(r=>r.json()).then((data: CampusEvent[])=>{
      const now = new Date();
      const upcoming = data.filter(e => new Date(e.date + "T" + e.endTime + "+05:30") > now)
        .sort((a,b)=>(a.date + a.startTime).localeCompare(b.date + b.startTime)).slice(0,3);
      if (!controller.signal.aborted) { setEvents(upcoming); setStatus("No upcoming events have been approved yet."); }
    }).catch(()=>{if (!controller.signal.aborted) setStatus("Campus events could not be loaded.");});
    return ()=>controller.abort();
  }, []);
  return <><Hero/><section className="mx-auto max-w-7xl px-6 py-10">
    <div className="flex flex-wrap items-center justify-between gap-3 mb-5"><h2 className="text-2xl font-bold">Upcoming campus events</h2><Link to="/events" className="text-blue-700 font-semibold">View all events →</Link></div>
    {events.length ? <div className="grid gap-4 md:grid-cols-3">{events.map(e=><article key={e.id} className="rounded-xl bg-white border border-slate-200 p-5">
      <p className="text-blue-700 font-semibold">{e.date} · {e.startTime}</p><h3 className="text-xl font-bold my-2">{e.title}</h3><p>{e.clubName}{e.venue && " · " + e.venue}</p></article>)}</div>
      : <p className="rounded-xl border border-slate-200 bg-white p-6" role="status">{status}</p>}
  </section></>;
}
