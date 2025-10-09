import { useState } from 'react';
import { useCasesStore } from '../../store/cases';
import type { Rujukan } from '../../types';

export default function UpdateRujukanForm({ caseId, initial, onSubmitted }: { caseId: string; initial: Rujukan | null | undefined; onSubmitted: () => void }) {
  const updateRujukan = useCasesStore((s) => s.updateRujukan);
  const [instansi, setInstansi] = useState<string>(initial?.instansi ?? '');
  const [kontak, setKontak] = useState<string>(initial?.kontak ?? '');
  const [tanggal, setTanggal] = useState<string>(initial?.tanggal ? initial.tanggal.slice(0, 10) : '');

  function submit(e: React.FormEvent) {
    e.preventDefault();
    const value: Rujukan = { instansi, kontak: kontak || undefined, tanggal: tanggal ? new Date(tanggal).toISOString() : undefined };
    updateRujukan(caseId, instansi ? value : null);
    onSubmitted();
  }

  return (
    <form className="space-y-4" onSubmit={submit}>
      <div>
        <label className="block text-sm font-medium mb-1">Instansi</label>
        <input value={instansi} onChange={(e) => setInstansi(e.target.value)} className="w-full border rounded-md px-3 py-2" placeholder="Nama instansi rujukan" />
      </div>
      <div>
        <label className="block text-sm font-medium mb-1">Kontak</label>
        <input value={kontak} onChange={(e) => setKontak(e.target.value)} className="w-full border rounded-md px-3 py-2" placeholder="Kontak (opsional)" />
      </div>
      <div>
        <label className="block text-sm font-medium mb-1">Tanggal</label>
        <input type="date" value={tanggal} onChange={(e) => setTanggal(e.target.value)} className="w-full border rounded-md px-3 py-2" />
      </div>
      <div className="flex justify-between items-center">
        <button type="button" onClick={() => { setInstansi(''); setKontak(''); setTanggal(''); }} className="text-sm text-gray-600">Kosongkan</button>
        <button type="submit" className="bg-blue-600 text-white px-4 py-2 rounded-md">Simpan</button>
      </div>
    </form>
  );
}
