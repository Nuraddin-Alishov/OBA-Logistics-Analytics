# OBA Logistics Analytics

### Pərakəndə Ticarətdə Logistika Analitikası

Python, Oracle SQL və Power BI vasitəsilə pərakəndə ticarət sektorunda logistika əməliyyatlarının təhlili, xərclərin optimallaşdırılması, ehtiyatların idarə edilməsi, təchizatçıların və çatdırılma fəaliyyətinin qiymətləndirilməsi üzrə hazırlanmış kompleks Data Analytics layihəsi.

Layihənin əsas məqsədi məlumatları biznes baxımından əhəmiyyətli nəticələrə çevirmək, əməliyyat səmərəliliyini qiymətləndirmək və logistika xərclərinin azaldılması imkanlarını müəyyən etməkdir.

> **Qeyd:** Bu, OBA-nın fəaliyyət modelindən ilhamlanaraq yaradılmış sintetik məlumatlar əsasında hazırlanmış müstəqil tədris və portfolio layihəsidir. Layihə OBA ilə əlaqəli deyil və şirkətin real daxili məlumatlarından istifadə etmir.

---

## 1. Layihə haqqında

Layihə 2024-cü ilin yanvar ayından 2026-cı ilin dekabr ayına qədər olan 36 aylıq simulyasiya edilmiş pərakəndə ticarət və logistika məlumatlarını əhatə edir.

Dataset aşağıdakı obyektləri əhatə edir:

- 80 şərti mağaza
- 240 məhsul
- 35 təchizatçı
- 5 anbar
- 40 nəqliyyat vasitəsi
- Aylıq satış, ehtiyat, alış, çatdırılma, logistika büdcəsi və xərc məlumatları

Təhlilin əsas istiqaməti logistika xərclərinə təsir edən amilləri müəyyənləşdirmək, əməliyyat göstəricilərini qiymətləndirmək və optimallaşdırma imkanlarını araşdırmaqdır.

---

## 2. İstifadə olunan texnologiyalar

| Texnologiya | İstifadə məqsədi |
|---|---|
| Python | Məlumatların emalı, təhlili və proqnozlaşdırılması |
| Pandas | Məlumatların təmizlənməsi və manipulyasiyası |
| NumPy | Riyazi və statistik əməliyyatlar |
| Matplotlib | Məlumatların vizuallaşdırılması |
| Statsmodels | Zaman sıralarının proqnozlaşdırılması |
| Scikit-learn | Proqnoz nəticələrinin qiymətləndirilməsi |
| Oracle SQL | Verilənlər bazasında sorğular və biznes təhlilləri |
| Power BI | İnteraktiv dashboard və hesabatlar |
| DAX | Analitik ölçülərin və hesablamaların yaradılması |
| Power Query | Məlumatların transformasiyası |

---

## 3. Layihənin strukturu

```text
OBA-Logistics-Analytics/
│
├── Dataset/
│   └── CSV/
│       └── 16 sıxılmış CSV faylı
│
├── Python/
│   └── OBA_Logistika_Analytics.ipynb
│
├── SQL/
│   └── OBA_Logistika_SQL_Portfolio.sql
│
├── PowerBI/
│   ├── OBA_Logistika_PowerBI_Portfolio.pbix
│   └── OBA_Logistika_Dashboard.pdf
│
├── Presentation/
│   ├── OBA_Logistika_Teqdimat.pptx
│   └── OBA_Logistika_Teqdimat.pdf
│
└── README.md
```

---

## 4. Araşdırılan biznes sualları

Layihə çərçivəsində 10 əsas biznes sualı araşdırılmışdır:

1. Hansı mağazalarda logistika xərcləri daha yüksəkdir?
2. Hansı məhsul və kateqoriyalar daha çox logistika xərci yaradır?
3. Hansı təchizatçılar daha effektiv fəaliyyət göstərir?
4. Hansı mağaza və məhsullarda artıq ehtiyat ehtimalı mövcuddur?
5. Logistika xərclərinə təsir edən əsas amillər hansılardır?
6. Faktiki logistika xərcləri büdcədən harada və nə üçün fərqlənir?
7. Gələcək dövrlər üçün logistika xərclərini necə proqnozlaşdırmaq olar?
8. Çatdırılmaların sayı ilə logistika xərcləri arasında hansı əlaqə mövcuddur?
9. Satışların artımı logistika xərclərinə necə təsir edir?
10. Logistika əməliyyatlarının optimallaşdırılması üçün hansı imkanlar mövcuddur?

---

## 5. Python ilə məlumatların təhlili

Python layihənin məlumatların emalı və analitik təhlil mərhələsində istifadə edilmişdir.

Əsas iş istiqamətləri:

- CSV datasetlərinin oxunması və emalı
- Məlumatların ilkin araşdırılması (Exploratory Data Analysis)
- Məlumat keyfiyyətinin yoxlanılması
- Aylıq logistika xərclərinin təhlili
- Zaman sıraları üzrə proqnozlaşdırma
- Proqnoz nəticələrinin qiymətləndirilməsi

### 2027-ci il üçün proqnoz

Logistika xərclərinin gələcək dinamikasını qiymətləndirmək məqsədilə Holt-Winters Exponential Smoothing modeli tətbiq edilmişdir.

Model 2024–2025-ci illərin məlumatları əsasında öyrədilmiş, 2026-cı ilin faktiki nəticələri ilə yoxlanılmış və 2027-ci il üçün proqnoz hazırlanmışdır.

Modelin qiymətləndirilməsində aşağıdakı metriklərdən istifadə edilmişdir:

- MAE
- RMSE
- MAPE

---

## 6. Oracle SQL ilə biznes təhlili

Oracle SQL vasitəsilə məlumat bazasında strukturlaşdırılmış sorğular hazırlanmış və biznes sualları üzrə təhlillər aparılmışdır.

Əsas təhlil istiqamətləri:

- Mağazalar üzrə logistika xərclərinin müqayisəsi
- Məhsul və kateqoriyalar üzrə xərc təhlili
- Təchizatçıların fəaliyyətinin qiymətləndirilməsi
- Ehtiyatların idarə edilməsinin təhlili
- Büdcə və faktiki xərclərin müqayisəsi
- Çatdırılma və logistika əməliyyatlarının təhlili
- Satış və logistika xərcləri arasındakı əlaqənin araşdırılması
- Xərclərin optimallaşdırılması imkanlarının müəyyən edilməsi

---

## 7. Power BI Dashboard

Analitik nəticələrin vizuallaşdırılması və biznes göstəricilərinin interaktiv şəkildə izlənilməsi üçün 6 səhifədən ibarət Power BI hesabatı hazırlanmışdır.

| Səhifə | Məzmun |
|---|---|
| 1. İcraçı Xülasə | Ümumi logistika göstəriciləri və əsas KPI-lar |
| 2. Mağaza və Məhsul Analitikası | Mağaza və məhsul səviyyəsində xərc təhlili |
| 3. Təchizat və Ehtiyat Analitikası | Təchizatçı fəaliyyəti və ehtiyatların təhlili |
| 4. Büdcə və Xərc Nəzarəti | Büdcə və faktiki xərclərin müqayisəsi |
| 5. Çatdırılma və Logistika Əməliyyatları | Çatdırılma və əməliyyat göstəriciləri |
| 6. Logistika Xərclərinin Optimallaşdırılması | Xərc amilləri və optimallaşdırma imkanları |

### Dashboard-a baxış

📄 [Power BI Dashboard-u PDF formatında aç](PowerBI/OBA_Logistika_Dashboard.pdf)

İnteraktiv dashboard faylı: `PowerBI` qovluğundakı `.pbix` faylı.

---

## 8. Layihə təqdimatı

Layihənin analitik nəticələrini, əsas biznes suallarını və əldə edilən tapıntıları əhatə edən təqdimat:

- [PowerPoint Presentation](./Presentation/OBA_Logistika_Analytics.pptx)
- [PDF Presentation](./Presentation/OBA_Logistika_Analytics.pdf)

---

## 9. Dataset haqqında

Layihədə 36 aylıq simulyasiya edilmiş əməliyyat məlumatlarından istifadə edilmişdir.

Məlumatlar GitHub repozitoriyasında `.csv.gz` formatında saxlanılır. Bu format faylların ölçüsünü azaltmağa və Pandas vasitəsilə birbaşa oxumağa imkan verir.

Nümunə:

```python
import pandas as pd

df = pd.read_csv(
    "Dataset/CSV/FaktSatisAyliq.csv.gz",
    compression="gzip"
)
```

---

## 10. Vacib qeydlər

- Dataset tamamilə sintetikdir və tədris məqsədilə yaradılmışdır.
- Mağazalar, məhsullar, təchizatçılar və əməliyyat məlumatları şərtidir.
- Ehtiyatlar üzrə istifadə olunan bəzi hədlər analitik fərziyyələrdir, rəsmi şirkət siyasəti deyil.
- Proqnoz nəticələri model hesablamalarına əsaslanan təxminlərdir.
- Verilənlər bazasına giriş məlumatları (şifrə və digər məxfi məlumatlar) repozitoriyaya əlavə edilməməlidir.

---

## 11. Müəllif

**Nuraddin Alishov**  
Data Analyst

Portfolio: https://nuraddin-portfolio.netlify.app

---

*Bu layihə praktiki Data Analytics bacarıqlarının nümayiş etdirilməsi məqsədilə hazırlanmışdır.*
