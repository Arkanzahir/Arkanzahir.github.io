import { NavLink } from 'react-router-dom';

export default function Navbar() {
  const base = 'px-4 py-2 rounded-md';
  const linkClass = ({ isActive }: { isActive: boolean }) =>
    `${base} ${isActive ? 'bg-blue-600 text-white' : 'text-gray-700 hover:bg-gray-100'}`;

  return (
    <nav className="w-full border-b bg-white">
      <div className="max-w-7xl mx-auto px-4 py-3 flex items-center justify-between">
        <div className="font-semibold text-lg">SAPA 129 – Monitoring Kasus</div>
        <div className="flex gap-2">
          <NavLink to="/" className={linkClass} end>
            Dashboard
          </NavLink>
          <NavLink to="/cases" className={linkClass}>
            Kasus
          </NavLink>
        </div>
      </div>
    </nav>
  );
}
