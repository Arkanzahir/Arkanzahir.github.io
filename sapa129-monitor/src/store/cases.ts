import { create } from 'zustand';
import { persist, createJSONStorage } from 'zustand/middleware';
import { format } from 'date-fns';
import type { Kasus, CaseProgress, StatusKasus, Rujukan, JenisKasus, RiskLevel, GenderType, KategoriKorban } from '../types';

function generateId(prefix: string = 'id'): string {
  return `${prefix}_${Math.random().toString(36).slice(2, 8)}_${Date.now().toString(36)}`;
}

function kategoriFromUmur(umur: number): KategoriKorban {
  return umur < 18 ? 'Anak' : 'Dewasa';
}

function createSampleCases(): Kasus[] {
  const pendampingList = ['Ayu', 'Budi', 'Citra'];
  const jenisList: JenisKasus[] = ['KDRT', 'Kekerasan Seksual', 'Penelantaran', 'Bullying', 'Eksploitasi', 'Lainnya'];
  const risikoList: RiskLevel[] = ['Rendah', 'Sedang', 'Tinggi'];
  const genderList: GenderType[] = ['Perempuan', 'Laki-laki'];

  const today = new Date();
  const makeCase = (idx: number): Kasus => {
    const umur = 12 + (idx % 25);
    const jenis = jenisList[idx % jenisList.length];
    const risiko = risikoList[idx % risikoList.length];
    const pendamping = pendampingList[idx % pendampingList.length];
    const gender = genderList[idx % genderList.length];
    const id = generateId('kasus');
    return {
      id,
      nomorLaporan: `LAP-${format(today, 'yyyyMMdd')}-${(100 + idx).toString()}`,
      namaKorban: idx % 2 === 0 ? 'Siti Aminah' : 'Rahmat Hidayat',
      umur,
      jenisKelamin: gender,
      kategori: kategoriFromUmur(umur),
      jenisKasus: jenis,
      pendamping,
      risiko,
      statusKasus: idx % 5 === 0 ? 'Selesai' : idx % 2 === 0 ? 'Proses' : 'Baru',
      tanggalMasuk: new Date(today.getTime() - idx * 86400000).toISOString(),
      rujukan: null,
      progres: [
        {
          id: generateId('prog'),
          tanggal: new Date(today.getTime() - idx * 86400000).toISOString(),
          deskripsi: 'Pencatatan awal kasus',
          dibuatOleh: pendamping,
          statusSetelah: null,
        },
      ],
    };
  };

  return Array.from({ length: 12 }, (_, i) => makeCase(i + 1));
}

export type CasesState = {
  cases: Kasus[];
  addCase: (kasus: Kasus) => void;
  addProgress: (caseId: string, progres: Omit<CaseProgress, 'id'> & { id?: string }, newStatus?: StatusKasus | null) => void;
  updateStatus: (caseId: string, status: StatusKasus) => void;
  updateRujukan: (caseId: string, rujukan: Rujukan | null) => void;
  seedIfEmpty: () => void;
};

export const useCasesStore = create<CasesState>()(
  persist(
    (set, get) => ({
      cases: [],
      addCase: (kasus) => set((state) => ({ cases: [kasus, ...state.cases] })),
      addProgress: (caseId, progres, newStatus) =>
        set((state) => {
          const id = progres.id ?? generateId('prog');
          const normalized: CaseProgress = { ...progres, id };
          return {
            cases: state.cases.map((k) => {
              if (k.id !== caseId) return k;
              const updatedStatus = newStatus ? newStatus : k.statusKasus;
              return {
                ...k,
                statusKasus: updatedStatus,
                progres: [normalized, ...k.progres],
              };
            }),
          };
        }),
      updateStatus: (caseId, status) =>
        set((state) => ({
          cases: state.cases.map((k) => (k.id === caseId ? { ...k, statusKasus: status } : k)),
        })),
      updateRujukan: (caseId, rujukan) =>
        set((state) => ({
          cases: state.cases.map((k) => (k.id === caseId ? { ...k, rujukan } : k)),
        })),
      seedIfEmpty: () => {
        const current = get().cases;
        if (!current || current.length === 0) {
          set({ cases: createSampleCases() });
        }
      },
    }),
    {
      name: 'sapa129-cases',
      storage: createJSONStorage(() => localStorage),
      version: 1,
    },
  ),
);
