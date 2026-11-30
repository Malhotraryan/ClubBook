import { Link } from "react-router-dom";
import SlotSearch from "../SlotSearch";

export default function Hero() {
  return <section className="campus-hero"><div className="hero-wrap">
    <div><h1>Find a space for your next club event.</h1>
      <p>Check room availability, request a booking and follow your event through approval.</p>
      <div className="hero-links"><Link to="/rooms">Browse all rooms →</Link><Link to="/events">Explore campus events →</Link></div>
    </div><SlotSearch />
  </div></section>;
}
