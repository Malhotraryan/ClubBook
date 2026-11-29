import { useEffect, useState } from "react";
import { Link, useSearchParams } from "react-router-dom";
import RoomCard, { type Room } from "../components/rooms/RoomCard";
import SlotSearch from "../components/SlotSearch";
import { apiFetch } from "../api";

export default function Rooms() {
  const [params] = useSearchParams();
  return <RoomResults key={params.toString()} query={params.toString()} />;
}

function RoomResults({ query }: { query: string }) {
  const [rooms, setRooms] = useState<Room[]>([]);
  const [term, setTerm] = useState("");
  const [seats, setSeats] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);
  useEffect(() => {
    const controller = new AbortController();
    apiFetch(query ? "/api/rooms/available?" + query : "/api/rooms", { signal: controller.signal })
      .then(response => response.json()).then(data => { if (!controller.signal.aborted) setRooms(data); })
      .catch(err => { if (!controller.signal.aborted) setError(err.message); })
      .finally(() => { if (!controller.signal.aborted) setLoading(false); });
    return () => controller.abort();
  }, [query]);
  const filtered = rooms.filter(room => room.capacity >= Number(seats)
    && (room.name + " " + room.building).toLowerCase().includes(term.trim().toLowerCase()));
  return <section className="catalogue">
    <div className="catalogue-intro"><div><h1>Room directory</h1><p>Explore campus rooms or check a specific time slot.</p></div><SlotSearch /></div>
    <div className="directory-tools">
      <label>Room or building<input type="search" value={term} onChange={e => setTerm(e.target.value)} placeholder="Search the directory" /></label>
      <label>Minimum seats<input type="number" min="0" value={seats} onChange={e => setSeats(e.target.value)} placeholder="Any capacity" /></label>
      {query && <Link className="cb-link" to="/rooms">Clear time slot</Link>}
    </div>
    {loading ? <p role="status">Checking rooms…</p> : error ? <p role="alert">{error}</p> :
      <><h2 className="result-title">{filtered.length} {filtered.length === 1 ? "room" : "rooms"} {query ? "available for this slot" : "in the directory"}</h2>
      {filtered.length === 0 && <p>Try another time, a smaller group or a different building.</p>}
      <div className="grid gap-5 md:grid-cols-2 lg:grid-cols-3">{filtered.map(room =>
        <RoomCard key={room.id} room={room} slotQuery={query} />)}</div></>}
  </section>;
}
