import { useState } from 'react';
import { useCasesStore } from '../../store/cases';
import type { StatusKasus } from '../../types';

export default function ProgressForm({ caseId, onSubmitted }: { caseId: string; onSubmitted: () => void }) {
  const addProgress = useCasesStore((s) => s.addProgress);
  const [tanggal, setTanggal] = useState<string>(new Date().toISOString().slice(0, 10));
  const [deskripsi, setDeskripsi] = useState<string>('');
  const [status, setStatus] = useState<StatusKasus | ''>('');

  function submit(e: React.FormEvent) {
    e.preventDefault();
    if (!deskripsi.trim()) return;
    addProgress(
      caseId,
      {
        tanggal: new Date(tanggal).toISOString(),
        deskripsi,
      },
      status || null,
    );
    onSubmitted();
  }

  return (
    <form className="space-y-4" onSubmit={submit}>
      <div>
        <label className="block text-sm font-medium mb-1">Tanggal</label>
        <input type="date" value={tanggal} onChange={(e) => setTanggal(e.target.value)} className="w-full border rounded-md px-3 py-2" required />
      </div>
      <div>
        <label className="block text-sm font-medium mb-1">Deskripsi Progres</label>
        <textarea value={deskripsi} onChange={(e) => setDeskripsi(e.target.value)} className="w-full border rounded-md px-3 py-2" rows={4} required />
      </div>
      <div>
        <label className="block text-sm font-medium mb-1">Ubah Status (opsional)</label>
        <select value={status} onChange={(e) => setStatus(e.target.value as StatusKasus | '')} className="w-full border rounded-md px-3 py-2">
          <option value="">— Tidak mengubah —</option>
          <option value="Baru">Baru</option>
          <option value="Proses">Proses</option>
          <option value="Selesai">Selesai</option>
        </select>
      </div>
      <div className="flex justify-end gap-2">
        <button type="submit" className="bg-blue-600 text-white px-4 py-2 rounded-md">Simpan</button>
      </div>
    </form>
  );
}
