import { useEffect, useState, type FormEvent } from "react";
import { apiFetch } from "../api";
import type { Room } from "../components/rooms/RoomCard";

const blank = { id: "", name: "", building: "", capacity: 1 };
export default function AdminRooms() {
  const [rooms, setRooms] = useState<Room[]>([]);
  const [form, setForm] = useState(blank);
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  async function reload() { const response = await apiFetch("/api/rooms"); const data = await response.json(); setRooms(data); }
  useEffect(() => {
    apiFetch("/api/rooms").then(response => response.json()).then(setRooms).catch(e => setMessage(e.message));
  }, []);
  async function save(e: FormEvent) {
    e.preventDefault(); setBusy(true);
    try {
      await apiFetch(form.id ? "/api/rooms/" + encodeURIComponent(form.id) : "/api/rooms",
        {method: form.id ? "PUT" : "POST", body: JSON.stringify(form)});
      setForm(blank); await reload(); setMessage("Room saved.");
    } catch (e) { setMessage(e instanceof Error ? e.message : "Unable to save room."); }
    finally { setBusy(false); }
  }
  async function remove(room: Room) {
    if (!window.confirm("Remove " + room.name + " from the catalogue?")) return;
    setBusy(true);
    try { await apiFetch("/api/rooms/" + encodeURIComponent(room.id), {method:"DELETE"}); setForm(blank); await reload(); setMessage("Room removed."); }
    catch (e) { setMessage(e instanceof Error ? e.message : "Unable to remove room."); }
    finally { setBusy(false); }
  }
  return <section className="catalogue"><h1>Manage rooms</h1>
    <form onSubmit={save} className="directory-tools">
      <label>Room name<input required value={form.name} onChange={e=>setForm({...form,name:e.target.value})}/></label>
      <label>Building<input required value={form.building} onChange={e=>setForm({...form,building:e.target.value})}/></label>
      <label>Capacity<input required type="number" min="1" value={form.capacity} onChange={e=>setForm({...form,capacity:Number(e.target.value)})}/></label>
      <button disabled={busy} className="rounded-lg bg-blue-600 text-white px-4 py-2">{form.id ? "Save changes" : "Add room"}</button>
      {form.id && <button type="button" onClick={()=>setForm(blank)}>Cancel</button>}
    </form><p role="status">{message}</p>
    {rooms.map(room=><article key={room.id} className="flex flex-wrap items-center gap-4 bg-white p-4 border-b border-slate-200">
      <strong>{room.name}</strong><span>{room.building} · {room.capacity} seats</span>
      <button disabled={busy} className="ml-auto text-blue-700" onClick={()=>setForm(room)}>Edit</button>
      <button disabled={busy} onClick={()=>remove(room)}>Remove</button></article>)}</section>;
}
