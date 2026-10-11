# 📖 Proje Dokümantasyonu (README)

Bu doküman, sistemin nasıl inşa edildiğini ve nasıl çalıştırılacağını adım adım açıklamaktadır.

## 🏗️ 1. Veri Ön İşleme (Preprocessing)

Sistemin temelini oluşturan veriler çeşitli kaynaklardan aşağıdaki yöntemlerle toplanmış ve işlenmiştir:

*   **PDF Metin Çıkarımı (PyMuPDF):** Borsa İstanbul (borsaistanbul.com/finansal-okuryazarlik/dokumanlar) sitesindeki PDF dosyaları otomatik olarak indirilip içlerindeki yazılar düz metne çevrildi.
*   **Web Kazıma (BeautifulSoup):** Finansal Okuryazarlık (finansalokuryazarlik.gov.tr/) eğitim web sitelerindeki konu başlıkları ve paragraflar otomatik olarak toplanıp ayrıştırıldı.
*   **Videodan Metne (Whisper):** Eğitim videolarının sesleri metne dönüştürüldü (Google Drive üzerinden).
*   **Görselden Metin (OCR):** BIST Sözlük'teki görseller, optik karakter tanıma ile taranarak dijital metne aktarıldı.
*   **Manuel Veri Düzenleme:** Karmaşık yapıdaki işlem sözleşmeleri belirli bir şablon ve formata göre manuel olarak düzenlendi.

*Bu aşamanın sonucunda tüm veriler birleştirilerek `transcripts.json` dosyası oluşturulmuştur.*

## 🔄 2. Parçalama (Chunking)

Ön işleme sonucu oluşturulan `transcripts.json` dosyası, `Semantic-Aided_Recursive_Chunking.ipynb` not defteri ile aynı dizine eklenir. Bu dosya çalıştırıldığında veriler anlamsal olarak büyük ve küçük parçalara bölünerek aşağıdaki iki dosya üretilir:

1.  `parent_chunks.json` (Ana metin blokları)
2.  `child_chunks.json` (Arama için kullanılacak alt metin parçaları)

Biz bu chunk'ları lexical ve semantical search için, aynı zamanda database oluşturmak için kullanacağız. Kullanmak için bunları gerekli notebook'larla aynı dizine manuel olarak ekleyin.

## 🗄️ 3. Vektör Veritabanı Oluşturma (ChromaDB)

chromadb.ipynb not defterinin çalışabilmesi için bir önceki adımda oluşturulan parent_chunks.json ve child_chunks.json dosyaları bu defterin çalışma dizinine yüklenir. Bu defter çalıştırıldığında:

Veriler Türkçe dil desteği güçlü olan BAAI/bge-m3 embedding modeli kullanılarak vektörize edilir.
Yerel bir ChromaDB veritabanı oluşturulur ve vektörler buraya kaydedilir.
Colab ortamının geçici olmasından dolayı, veri kaybını önlemek amacıyla oluşturulan veritabanı otomatik olarak zip formatında sıkıştırılır ve Google Drive'a yedeklenir. Bu işlem oluşturulan dosyaların lokale indirilip MyDrive ana dizininin altına rag_verilerim klasörü içine manuel olarak eklenmelidir (aynı zamanda chunk dosyalarının burada bulunması gerekir).

## 🚀 4. Final RAG Sistemi ve API (RAG-Final.ipynb)

Sistemin son aşaması olan `RAG-Final.ipynb` dosyasının çalışabilmesi için aynı dizinde şunların bulunması zorunludur:

*   `chroma_db` (Oluşturulan vektör veritabanı klasörü)
*   `parent_chunks.json`
*   `child_chunks.json`

Bu dosyalar sağlandıktan sonra not defteri çalıştırılır. Sistem ayağa kalktığında **Cloudflare API** aracılığıyla dışa açık bir tünel oluşturularak dış dünyadan (Gradio vb. arayüzlerle) sorgu almaya hazır hale gelir.
