import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { useCasesStore } from '../store/cases';
import type { JenisKasus, RiskLevel, StatusKasus } from '../types';
import { formatDate } from '../utils/format';

export default function Cases() {
  const { cases, seedIfEmpty } = useCasesStore();
  useMemo(() => seedIfEmpty(), [seedIfEmpty]);

  const [q, setQ] = useState('');
  const [pendamping, setPendamping] = useState('');
  const [jenis, setJenis] = useState<JenisKasus | ''>('');
  const [status, setStatus] = useState<StatusKasus | ''>('');
  const [risiko, setRisiko] = useState<RiskLevel | ''>('');
  const [kategori, setKategori] = useState<'Anak' | 'Dewasa' | ''>('');

  const pendampingOptions = useMemo(() => Array.from(new Set(cases.map((c) => c.pendamping))), [cases]);
  const jenisOptions = useMemo(() => Array.from(new Set(cases.map((c) => c.jenisKasus))), [cases]);

  const filtered = useMemo(() => {
    return cases.filter((c) => {
      if (q && ![c.nomorLaporan, c.namaKorban, c.pendamping].some((v) => v.toLowerCase().includes(q.toLowerCase()))) return false;
      if (pendamping && c.pendamping !== pendamping) return false;
      if (jenis && c.jenisKasus !== jenis) return false;
      if (status && c.statusKasus !== status) return false;
      if (risiko && c.risiko !== risiko) return false;
      if (kategori && c.kategori !== kategori) return false;
      return true;
    });
  }, [cases, q, pendamping, jenis, status, risiko, kategori]);

  return (
    <div className="space-y-4">
      <div className="bg-white border rounded-lg p-4">
        <div className="grid grid-cols-1 md:grid-cols-6 gap-3">
          <input value={q} onChange={(e) => setQ(e.target.value)} placeholder="Cari laporan/nama/pendamping" className="border rounded-md px-3 py-2" />
          <select value={pendamping} onChange={(e) => setPendamping(e.target.value)} className="border rounded-md px-3 py-2">
            <option value="">Pendamping</option>
            {pendampingOptions.map((p) => (
              <option key={p} value={p}>{p}</option>
            ))}
          </select>
          <select value={jenis} onChange={(e) => setJenis(e.target.value as JenisKasus | '')} className="border rounded-md px-3 py-2">
            <option value="">Jenis</option>
            {jenisOptions.map((j) => (
              <option key={j} value={j}>{j}</option>
            ))}
          </select>
          <select value={status} onChange={(e) => setStatus(e.target.value as StatusKasus | '')} className="border rounded-md px-3 py-2">
            <option value="">Status</option>
            <option>Baru</option>
            <option>Proses</option>
            <option>Selesai</option>
          </select>
          <select value={risiko} onChange={(e) => setRisiko(e.target.value as RiskLevel | '')} className="border rounded-md px-3 py-2">
            <option value="">Risiko</option>
            <option>Rendah</option>
            <option>Sedang</option>
            <option>Tinggi</option>
          </select>
          <select value={kategori} onChange={(e) => setKategori(e.target.value as 'Anak' | 'Dewasa' | '')} className="border rounded-md px-3 py-2">
            <option value="">Kategori</option>
            <option>Anak</option>
            <option>Dewasa</option>
          </select>
        </div>
      </div>

      <div className="bg-white border rounded-lg">
        <table className="w-full text-sm">
          <thead>
            <tr className="bg-gray-50 text-left">
              <th className="p-2">No Laporan</th>
              <th className="p-2">Korban</th>
              <th className="p-2">Jenis</th>
              <th className="p-2">Pendamping</th>
              <th className="p-2">Risiko</th>
              <th className="p-2">Status</th>
              <th className="p-2">Masuk</th>
              <th className="p-2">Aksi</th>
            </tr>
          </thead>
          <tbody>
            {filtered.map((k) => (
              <tr key={k.id} className="border-t">
                <td className="p-2"><Link to={`/cases/${k.id}`} className="text-blue-600 hover:underline">{k.nomorLaporan}</Link></td>
                <td className="p-2">{k.namaKorban}</td>
                <td className="p-2">{k.jenisKasus}</td>
                <td className="p-2">{k.pendamping}</td>
                <td className="p-2">{k.risiko}</td>
                <td className="p-2">{k.statusKasus}</td>
                <td className="p-2">{formatDate(k.tanggalMasuk)}</td>
                <td className="p-2">
                  <Link to={`/cases/${k.id}`} className="text-blue-600 hover:underline">Detail</Link>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {filtered.length === 0 && <div className="p-4 text-center text-gray-600">Tidak ada data</div>}
      </div>
    </div>
  );
}
