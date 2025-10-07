# 🌱 Smart Farming Dashboard

Dashboard monitoring sensor pertanian pintar yang modern, interaktif, dan responsif dengan fitur real-time data visualization.

![Dashboard Preview](https://img.shields.io/badge/Status-Active-success)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?logo=css3&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?logo=javascript&logoColor=black)

## ✨ Fitur Utama

### 📊 Dashboard Interaktif
- **10 Sensor Real-time** - Monitoring data sensor secara langsung
- **Data Dinamis** - Update otomatis setiap 3 detik
- **Kartu Statistik** - Overview sistem dengan visual menarik
- **Grafik Live** - Visualisasi data historis dengan Chart.js

### 🎨 UI/UX Modern
- **Dark Mode** - Toggle tema gelap/terang dengan penyimpanan preferensi
- **Responsive Design** - Optimal di desktop, tablet, dan mobile
- **Smooth Animations** - Transisi dan animasi halus
- **Beautiful Icons** - Font Awesome icons untuk setiap sensor

### 📈 Data Monitoring
Dashboard ini memantau 10 parameter penting:

1. **Kelembaban (RH)** - Humidity monitoring (%)
2. **TDS** - Total Dissolved Solids (ppm)
3. **Kekeruhan (Turbidity)** - Tingkat kekeruhan air (NTU)
4. **Temperatur Air** - Water temperature (°C)
5. **Aliran Air** - Water flow rate
6. **Oksigen Terlarut** - Dissolved oxygen (ppm)
7. **Intensitas Cahaya** - Light intensity (Lux)
8. **Temperatur Udara** - Ambient temperature (°C)
9. **EC** - Electrical conductivity
10. **PH** - Tingkat keasaman air

## 🚀 Cara Menggunakan

### Metode 1: Langsung Buka File
1. Download semua file
2. Buka `index.html` di browser favorit Anda
3. Dashboard langsung berfungsi tanpa instalasi tambahan!

### Metode 2: Local Server (Opsional)
```bash
# Menggunakan Python
python -m http.server 8000

# Atau menggunakan Node.js
npx serve

# Atau menggunakan PHP
php -S localhost:8000
```

Kemudian buka browser dan akses `http://localhost:8000`

## 🎯 Fitur Lengkap

### Real-time Updates
- Data sensor diperbarui setiap 3 detik
- Simulasi data dengan variasi realistis
- Progress bar dinamis untuk beberapa sensor
- Status indicator berkedip menunjukkan sensor aktif

### Dark Mode
- Toggle tema gelap/terang dengan satu klik
- Preferensi disimpan di localStorage
- Chart otomatis menyesuaikan dengan tema
- Smooth transition antar tema

### Responsive Layout
- **Desktop (>1200px)**: 5 kolom sensor
- **Tablet (768px-1200px)**: 3 kolom sensor
- **Mobile (480px-768px)**: 2 kolom sensor
- **Small Mobile (<480px)**: 1 kolom sensor

### Statistics Cards
- **Sensor Aktif** - Jumlah sensor yang berfungsi
- **Data Points** - Total data yang terkumpul hari ini
- **Status Sistem** - Kondisi keseluruhan sistem
- **Efisiensi** - Persentase efisiensi operasional

### Interactive Charts
- Line chart untuk visualisasi trend
- Menampilkan 3 parameter utama: Kelembaban, Temperatur, PH
- Menyimpan 20 data point terakhir
- Auto-scroll untuk data terbaru

## 🛠️ Teknologi

- **HTML5** - Struktur halaman
- **CSS3** - Styling dengan CSS Variables untuk theming
- **JavaScript (Vanilla)** - Logika aplikasi dan real-time updates
- **Bootstrap 5.3** - Responsive grid system
- **Chart.js** - Data visualization library
- **Font Awesome 6.4** - Icon library

## 🎨 Kustomisasi

### Mengubah Warna Tema
Edit CSS variables di dalam tag `<style>`:
```css
:root {
  --bg-primary: #f5f5f5;
  --bg-secondary: white;
  --text-primary: #333;
  --text-secondary: #999;
  --border-color: #e5e5e5;
}
```

### Mengubah Interval Update
Edit interval di JavaScript:
```javascript
// Update every 3 seconds (3000ms)
setInterval(() => {
  updateSensorValues();
  updateChart();
}, 3000); // Ubah angka ini untuk interval berbeda
```

### Menambah/Mengurangi Sensor
1. Tambahkan data di object `sensorData`
2. Buat HTML card baru dengan struktur yang sama
3. Update fungsi `updateSensorValues()`

## 📱 Browser Support

| Browser | Version | Status |
|---------|---------|--------|
| Chrome | 90+ | ✅ Supported |
| Firefox | 88+ | ✅ Supported |
| Safari | 14+ | ✅ Supported |
| Edge | 90+ | ✅ Supported |
| Opera | 76+ | ✅ Supported |

## 🔧 Struktur File

```
smart-farming/
│
├── index.html          # File utama dashboard
└── README.md          # Dokumentasi (file ini)
```

## 💡 Tips Penggunaan

1. **Dark Mode**: Klik tombol di kanan atas untuk toggle tema
2. **Hover Effect**: Arahkan mouse ke sensor card untuk efek hover
3. **Chart Zoom**: Grafik akan auto-update dengan data terbaru
4. **Mobile**: Swipe horizontal untuk melihat semua sensor di mobile

## 🚧 Pengembangan Lebih Lanjut

Beberapa ide untuk pengembangan:
- [ ] Koneksi ke API real sensor (IoT)
- [ ] Export data ke CSV/Excel
- [ ] Notifikasi alert jika sensor di luar batas normal
- [ ] Historical data dengan date range picker
- [ ] Multi-language support (EN/ID)
- [ ] User authentication dan multi-user support
- [ ] WebSocket untuk real-time data tanpa polling

## 📄 Lisensi

Free to use untuk personal dan komersial. Silakan modifikasi sesuai kebutuhan Anda.

## 🤝 Kontribusi

Feel free to fork, improve, dan submit pull request!

## 📞 Support

Jika ada pertanyaan atau saran, silakan buat issue atau hubungi tim developer.

---

**Dibuat dengan ❤️ untuk Smart Farming Indonesia** 🇮🇩

*Dashboard ini menggunakan data simulasi. Untuk produksi, integrasikan dengan sensor IoT real Anda.*
