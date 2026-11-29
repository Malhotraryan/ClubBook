import { useNavigate, useSearchParams } from "react-router-dom";
import { useState, type FormEvent } from "react";

export default function SlotSearch() {
  const navigate = useNavigate();
  const [params] = useSearchParams();
  const today = new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Kolkata" }).format(new Date());
  const [tomorrow] = useState(() => new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Kolkata" }).format(new Date(Date.now() + 86400000)));
  function search(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = event.currentTarget;
    const values = new FormData(form);
    const query = new URLSearchParams();
    for (const [name, value] of values) query.set(name, String(value));
    const end = form.elements.namedItem("endTime") as HTMLInputElement;
    if (query.get("endTime")! <= query.get("startTime")!) {
      end.setCustomValidity("Choose an end time after the start."); end.reportValidity(); return;
    }
    navigate("/rooms?" + query.toString());
  }
  return <form className="slot-panel" key={params.toString()} onSubmit={search}
    onChange={e => (e.currentTarget.elements.namedItem("endTime") as HTMLInputElement).setCustomValidity("")}>
    <h2>Find an available room</h2>
    <div className="slot-fields">
      <label>Date<input type="date" name="date" required min={today} defaultValue={params.get("date") || tomorrow} /></label>
      <label>People<input type="number" name="attendees" required min="1" defaultValue={params.get("attendees") || "10"} /></label>
      <label>Start time<input type="time" name="startTime" required defaultValue={params.get("startTime") || "10:00"} /></label>
      <label>End time<input type="time" name="endTime" required defaultValue={params.get("endTime") || "11:00"} /></label>
    </div>
    <button className="cb-primary">Check availability <span aria-hidden="true">→</span></button>
    <p>All times are campus local time (IST).</p>
  </form>;
}
