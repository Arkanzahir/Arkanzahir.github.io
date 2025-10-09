import { useMemo } from 'react';
import { useCasesStore } from '../store/cases';
import { formatDate } from '../utils/format';
import { PieChart, Pie, Cell, BarChart, XAxis, YAxis, Tooltip, Bar, ResponsiveContainer } from 'recharts';

const COLORS = ['#2563eb', '#16a34a', '#ef4444', '#f59e0b', '#a855f7', '#06b6d4'];

export default function Dashboard() {
  const { cases, seedIfEmpty } = useCasesStore();
  // Seed on first render if empty
  useMemo(() => seedIfEmpty(), [seedIfEmpty]);

  const totalAktif = useMemo(() => cases.filter((c) => c.statusKasus !== 'Selesai').length, [cases]);
  const totalAnak = useMemo(() => cases.filter((c) => c.kategori === 'Anak').length, [cases]);
  const totalPerempuan = useMemo(() => cases.filter((c) => c.jenisKelamin === 'Perempuan').length, [cases]);
  const totalRisikoTinggi = useMemo(() => cases.filter((c) => c.risiko === 'Tinggi').length, [cases]);

  const kasusPerPendamping = useMemo(() => {
    const map = new Map<string, number>();
    for (const k of cases) map.set(k.pendamping, (map.get(k.pendamping) || 0) + 1);
    return Array.from(map.entries()).map(([name, value]) => ({ name, value }));
  }, [cases]);

  const distribusiJenis = useMemo(() => {
    const map = new Map<string, number>();
    for (const k of cases) map.set(k.jenisKasus, (map.get(k.jenisKasus) || 0) + 1);
    return Array.from(map.entries()).map(([name, value]) => ({ name, value }));
  }, [cases]);

  return (
    <div className="space-y-6">
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <KpiCard title="Total Aktif" value={totalAktif} />
        <KpiCard title="Anak" value={totalAnak} />
        <KpiCard title="Perempuan" value={totalPerempuan} />
        <KpiCard title="Risiko Tinggi" value={totalRisikoTinggi} />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="bg-white rounded-lg border p-4">
          <h3 className="font-semibold mb-2">Kasus per Pendamping</h3>
          <div className="h-64">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={kasusPerPendamping}>
                <XAxis dataKey="name" />
                <YAxis allowDecimals={false} />
                <Tooltip />
                <Bar dataKey="value" fill="#2563eb" radius={[4,4,0,0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>

        <div className="bg-white rounded-lg border p-4">
          <h3 className="font-semibold mb-2">Distribusi Jenis Kasus</h3>
          <div className="h-64">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie data={distribusiJenis} dataKey="value" nameKey="name" cx="50%" cy="50%" outerRadius={90} label>
                  {distribusiJenis.map((_, idx) => (
                    <Cell key={idx} fill={COLORS[idx % COLORS.length]} />
                  ))}
                </Pie>
                <Tooltip />
              </PieChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>

      <div className="bg-white rounded-lg border p-4">
        <h3 className="font-semibold mb-2">Aktivitas Terbaru</h3>
        <ul className="divide-y">
          {cases.slice(0, 5).map((k) => (
            <li key={k.id} className="py-2 text-sm text-gray-700">
              {k.nomorLaporan} • {k.jenisKasus} • {formatDate(k.tanggalMasuk)}
            </li>
          ))}
        </ul>
      </div>
    </div>
  );
}

function KpiCard({ title, value }: { title: string; value: number }) {
  return (
    <div className="bg-white rounded-lg border p-4">
      <div className="text-sm text-gray-600">{title}</div>
      <div className="text-2xl font-semibold">{value}</div>
    </div>
  );
}
