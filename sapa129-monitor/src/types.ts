export type GenderType = 'Perempuan' | 'Laki-laki';
export type RiskLevel = 'Rendah' | 'Sedang' | 'Tinggi';
export type StatusKasus = 'Baru' | 'Proses' | 'Selesai';
export type JenisKasus =
  | 'KDRT'
  | 'Kekerasan Seksual'
  | 'Penelantaran'
  | 'Bullying'
  | 'Eksploitasi'
  | 'Lainnya';

export type KategoriKorban = 'Anak' | 'Dewasa';

export type CaseProgress = {
  id: string;
  tanggal: string; // ISO date
  deskripsi: string;
  dibuatOleh?: string;
  statusSetelah?: StatusKasus | null;
};

export type Rujukan = {
  instansi: string;
  kontak?: string;
  tanggal?: string; // ISO date
};

export type Kasus = {
  id: string;
  nomorLaporan: string;
  namaKorban: string;
  umur: number;
  jenisKelamin: GenderType;
  kategori: KategoriKorban;
  jenisKasus: JenisKasus;
  pendamping: string;
  risiko: RiskLevel;
  statusKasus: StatusKasus;
  tanggalMasuk: string; // ISO date
  rujukan?: Rujukan | null;
  progres: CaseProgress[];
};
