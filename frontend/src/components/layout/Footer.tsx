import { Link } from "react-router-dom";
export default function Footer() {
  return <footer className="campus-footer"><strong>ClubBook</strong>
    <nav aria-label="Footer"><Link to="/rooms">Room directory</Link><Link to="/events">Campus events</Link></nav></footer>;
}
