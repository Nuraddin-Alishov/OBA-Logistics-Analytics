-- OBA-ÜSLUBLU PƏRAKƏNDƏ LOGİSTİKA ANALİTİKASI
-- Portfolio SQL sorğuları | Oracle SQL
-- Məlumat dövrü: 2024–2026 | Simulyasiya edilmiş məlumatlar
-- Bu fayl biznes mövzularına görə qruplaşdırılmış sorğuları ehtiva edir.



-- ---------------------------------------------------------------------
-- 00. DATASET VƏ STRUKTUR YOXLAMASI
-- ---------------------------------------------------------------------

SELECT 'DIMANBAR' AS CEDVEL, COUNT(*) AS SETIR_SAYI FROM DIMANBAR
UNION ALL
SELECT 'DIMAY', COUNT(*) FROM DIMAY
UNION ALL
SELECT 'DIMMAGAZA', COUNT(*) FROM DIMMAGAZA
UNION ALL
SELECT 'DIMMEHSUL', COUNT(*) FROM DIMMEHSUL
UNION ALL
SELECT 'DIMNEQLIYYAT', COUNT(*) FROM DIMNEQLIYYAT
UNION ALL
SELECT 'DIMTARIX', COUNT(*) FROM DIMTARIX
UNION ALL
SELECT 'DIMTECHIZATCI', COUNT(*) FROM DIMTECHIZATCI
UNION ALL
SELECT 'KORPUMEHSULTECHIZATCI', COUNT(*) FROM KORPUMEHSULTECHIZATCI
UNION ALL
SELECT 'FAKTSATISAYLIQ', COUNT(*) FROM FAKTSATISAYLIQ
UNION ALL
SELECT 'FAKTEHTIYATAYLIQ', COUNT(*) FROM FAKTEHTIYATAYLIQ
UNION ALL
SELECT 'FAKTALISAYLIQ', COUNT(*) FROM FAKTALISAYLIQ
UNION ALL
SELECT 'FAKTCATDIRILMAAYLIQ', COUNT(*) FROM FAKTCATDIRILMAAYLIQ
UNION ALL
SELECT 'FAKTLOGISTIKAXERCAYLIQ', COUNT(*) FROM FAKTLOGISTIKAXERCAYLIQ
UNION ALL
SELECT 'FAKTLOGISTIKAMEHSULBOLGU', COUNT(*) FROM FAKTLOGISTIKAMEHSULBOLGU
UNION ALL
SELECT 'FAKTLOGISTIKABUDCEAYLIQ', COUNT(*) FROM FAKTLOGISTIKABUDCEAYLIQ
UNION ALL
SELECT 'DATASET_XULASE', COUNT(*) FROM DATASET_XULASE;


-- ---------------------------------------------------------------------
-- 01. MAĞAZA VƏ MƏHSUL XƏRCLƏRİ
-- ---------------------------------------------------------------------

WITH LOGISTIKA AS (
    SELECT
        MAGAZAID,
        SUM(FaktikiXercAZN) AS LOGISTIKA_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY MAGAZAID
),
SATIS AS (
    SELECT
        MAGAZAID,
        SUM(XalisSatisAZN) AS UMUMI_SATIS
    FROM FAKTSATISAYLIQ
    GROUP BY MAGAZAID
)
SELECT
    M.MAGAZAID,
    M.MAGAZAADI,
    L.LOGISTIKA_XERCI,
    S.UMUMI_SATIS,
    ROUND(
        L.LOGISTIKA_XERCI / NULLIF(S.UMUMI_SATIS, 0) * 100,
        2
    ) AS LOGISTIKA_SATIS_FAIZI
FROM DIMMAGAZA M
LEFT JOIN LOGISTIKA L
    ON M.MAGAZAID = L.MAGAZAID
LEFT JOIN SATIS S
    ON M.MAGAZAID = S.MAGAZAID
ORDER BY LOGISTIKA_XERCI DESC;






WITH KATEQORIYA_XERC AS (
    SELECT
        M."Kateqoriya",
        SUM(L."BolusdurulmusLogistikaXerciAZN") AS LOGISTIKA_XERCI
    FROM FAKTLOGISTIKAMEHSULBOLGU L
    JOIN DIMMEHSUL M
        ON L."MehsulID" = M."MehsulID"
    GROUP BY M."Kateqoriya"
),
KATEQORIYA_SATIS AS (
    SELECT
        M."Kateqoriya",
        SUM(S."XalisSatisAZN") AS UMUMI_SATIS
    FROM FAKTSATISAYLIQ S
    JOIN DIMMEHSUL M
        ON S."MehsulID" = M."MehsulID"
    GROUP BY M."Kateqoriya"
)
SELECT
    K."Kateqoriya",
    K.LOGISTIKA_XERCI,
    S.UMUMI_SATIS,
    ROUND(
        K.LOGISTIKA_XERCI / NULLIF(S.UMUMI_SATIS, 0) * 100,
        2
    ) AS LOGISTIKA_SATIS_FAIZI,
    ROUND(
        K.LOGISTIKA_XERCI /
        SUM(K.LOGISTIKA_XERCI) OVER () * 100,
        2
    ) AS UMUMI_XERCDE_PAY_FAIZI
FROM KATEQORIYA_XERC K
LEFT JOIN KATEQORIYA_SATIS S
    ON K."Kateqoriya" = S."Kateqoriya"
ORDER BY K.LOGISTIKA_XERCI DESC;


-- ---------------------------------------------------------------------
-- 02. TƏCHİZATÇI PERFORMANSI
-- ---------------------------------------------------------------------

WITH TECHIZATCI_ANALIZ AS (
    SELECT
        T."TechizatciID" AS TECH_ID,
        T."TechizatciAdi" AS TECH_ADI,
        T."TechizatciNovu" AS TECH_NOVU,
        T."EsasRegion" AS REGION,
        COUNT(*) AS ALIS_EMELIYYATI,
        SUM(A."AlisVahidi") AS ALINAN_VAHID,
        SUM(A."AlisDeyeriAZN") AS UMUMI_ALIS_DEYERI,
        ROUND(AVG(A."FaktikiCatdirilmaMuddetiGun"), 2) AS ORTA_CATDIRILMA_GUNU,
        ROUND(
            AVG(
                CASE
                    WHEN A."VaxtindaElameti" = 'Bəli' THEN 1
                    ELSE 0
                END
            ) * 100, 2
        ) AS VAXTINDA_CATDIRILMA_FAIZI
    FROM FAKTALISAYLIQ A
    JOIN DIMTECHIZATCI T
        ON A."TechizatciID" = T."TechizatciID"
    GROUP BY
        T."TechizatciID",
        T."TechizatciAdi",
        T."TechizatciNovu",
        T."EsasRegion"
)
SELECT
    TECH_ID,
    TECH_ADI,
    TECH_NOVU,
    REGION,
    ALIS_EMELIYYATI,
    ALINAN_VAHID,
    UMUMI_ALIS_DEYERI,
    ORTA_CATDIRILMA_GUNU,
    VAXTINDA_CATDIRILMA_FAIZI,
    ROUND(
        UMUMI_ALIS_DEYERI /
        NULLIF(SUM(UMUMI_ALIS_DEYERI) OVER (), 0) * 100,
        2
    ) AS ALISDE_PAY_FAIZI
FROM TECHIZATCI_ANALIZ
ORDER BY
    VAXTINDA_CATDIRILMA_FAIZI DESC,
    ORTA_CATDIRILMA_GUNU ASC;


-- ---------------------------------------------------------------------
-- 03. EHTİYAT ANALİZİ
-- ---------------------------------------------------------------------

WITH SON_EHTIYAT AS (
    SELECT
        "MagazaID",
        "MehsulID",
        "QaliqVahid",
        "EhtiyatDeyeriAZN",
        "TexminiTeminatGunleri"
    FROM FAKTEHTIYATAYLIQ
    WHERE "SnapshotTarixi" = TO_DATE('31.12.2026', 'DD.MM.YYYY')
),

SON_3_AY_SATIS AS (
    SELECT
        "MagazaID",
        "MehsulID",
        SUM("SatilanVahid") AS SATIS_3AY
    FROM FAKTSATISAYLIQ
    WHERE "AyBaslangici" >= TO_DATE('01.10.2026', 'DD.MM.YYYY')
      AND "AyBaslangici" <= TO_DATE('01.12.2026', 'DD.MM.YYYY')
    GROUP BY
        "MagazaID",
        "MehsulID"
)

SELECT
    M."MagazaAdi",
    P."MehsulAdi",
    P."Kateqoriya",
    E."QaliqVahid",
    E."EhtiyatDeyeriAZN",
    NVL(S.SATIS_3AY, 0) AS SATIS_3AY,

    ROUND(NVL(S.SATIS_3AY, 0) / 92, 2) AS GUNLUK_ORTA_SATIS,

    CASE
        WHEN NVL(S.SATIS_3AY, 0) = 0 THEN NULL
        ELSE ROUND(E."QaliqVahid" / (S.SATIS_3AY / 92), 2)
    END AS EHTIYAT_TEMINAT_GUNU,

    E."TexminiTeminatGunleri",

    CASE
        WHEN NVL(S.SATIS_3AY, 0) = 0
             AND E."QaliqVahid" > 0
            THEN 'Satış yoxdur'
        WHEN S.SATIS_3AY > 0
             AND E."QaliqVahid" / (S.SATIS_3AY / 92) > 60
            THEN 'Yüksək ehtiyat'
        WHEN S.SATIS_3AY > 0
             AND E."QaliqVahid" / (S.SATIS_3AY / 92) < 7
            THEN 'Aşağı ehtiyat'
        ELSE 'Normal'
    END AS EHTIYAT_STATUSU

FROM SON_EHTIYAT E

JOIN DIMMAGAZA M
    ON E."MagazaID" = M."MagazaID"

JOIN DIMMEHSUL P
    ON E."MehsulID" = P."MehsulID"

LEFT JOIN SON_3_AY_SATIS S
    ON E."MagazaID" = S."MagazaID"
   AND E."MehsulID" = S."MehsulID"

ORDER BY
    EHTIYAT_TEMINAT_GUNU DESC NULLS FIRST;






WITH SON_EHTIYAT AS (
    SELECT
        "MagazaID",
        "MehsulID",
        "QaliqVahid",
        "EhtiyatDeyeriAZN"
    FROM FAKTEHTIYATAYLIQ
    WHERE "SnapshotTarixi" = TO_DATE('31.12.2026', 'DD.MM.YYYY')
),
SATIS_3AY AS (
    SELECT
        "MagazaID",
        "MehsulID",
        SUM("SatilanVahid") AS SATIS_3AY
    FROM FAKTSATISAYLIQ
    WHERE "AyBaslangici" >= TO_DATE('01.10.2026', 'DD.MM.YYYY')
      AND "AyBaslangici" <= TO_DATE('01.12.2026', 'DD.MM.YYYY')
    GROUP BY "MagazaID", "MehsulID"
),
MEHSUL_ANALIZ AS (
    SELECT
        P."Kateqoriya",
        E."EhtiyatDeyeriAZN",
        E."QaliqVahid",
        NVL(S.SATIS_3AY, 0) AS SATIS_3AY,
        CASE
            WHEN NVL(S.SATIS_3AY, 0) = 0 THEN 'Satış yoxdur'
            WHEN E."QaliqVahid" / (S.SATIS_3AY / 92) > 60
                THEN 'Yüksək ehtiyat'
            WHEN E."QaliqVahid" / (S.SATIS_3AY / 92) < 7
                THEN 'Aşağı ehtiyat'
            ELSE 'Normal'
        END AS STATUS
    FROM SON_EHTIYAT E
    JOIN DIMMEHSUL P
        ON E."MehsulID" = P."MehsulID"
    LEFT JOIN SATIS_3AY S
        ON E."MagazaID" = S."MagazaID"
       AND E."MehsulID" = S."MehsulID"
)
SELECT
    "Kateqoriya",
    COUNT(*) AS MEHSUL_SAYI,
    ROUND(SUM("EhtiyatDeyeriAZN"), 2) AS UMUMI_EHTIYAT_AZN,
    SUM(CASE WHEN STATUS = 'Yüksək ehtiyat' THEN 1 ELSE 0 END)
        AS YUKSEK_EHTIYAT_SAYI,
    SUM(CASE WHEN STATUS = 'Satış yoxdur' THEN 1 ELSE 0 END)
        AS SATISSIZ_MEHSUL_SAYI,
    ROUND(
        SUM(CASE WHEN STATUS = 'Yüksək ehtiyat'
            THEN "EhtiyatDeyeriAZN" ELSE 0 END), 2
    ) AS YUKSEK_EHTIYAT_DEYERI
FROM MEHSUL_ANALIZ
GROUP BY "Kateqoriya"
ORDER BY YUKSEK_EHTIYAT_DEYERI DESC;






WITH SON_EHTIYAT AS (
    SELECT
        "MagazaID",
        "MehsulID",
        "QaliqVahid",
        "EhtiyatDeyeriAZN"
    FROM FAKTEHTIYATAYLIQ
    WHERE "SnapshotTarixi" = TO_DATE('31.12.2026', 'DD.MM.YYYY')
),
SATIS_3AY AS (
    SELECT
        "MagazaID",
        "MehsulID",
        SUM("SatilanVahid") AS SATIS_3AY
    FROM FAKTSATISAYLIQ
    WHERE "AyBaslangici" >= TO_DATE('01.10.2026', 'DD.MM.YYYY')
      AND "AyBaslangici" <= TO_DATE('01.12.2026', 'DD.MM.YYYY')
    GROUP BY "MagazaID", "MehsulID"
),
ANALIZ AS (
    SELECT
        E."MagazaID",
        E."EhtiyatDeyeriAZN",
        CASE
            WHEN NVL(S.SATIS_3AY, 0) = 0 THEN 'Satış yoxdur'
            WHEN E."QaliqVahid" / (S.SATIS_3AY / 92) > 60
                THEN 'Yüksək ehtiyat'
            WHEN E."QaliqVahid" / (S.SATIS_3AY / 92) < 7
                THEN 'Aşağı ehtiyat'
            ELSE 'Normal'
        END AS STATUS
    FROM SON_EHTIYAT E
    LEFT JOIN SATIS_3AY S
        ON E."MagazaID" = S."MagazaID"
       AND E."MehsulID" = S."MehsulID"
)
SELECT
    M."MagazaID",
    M."MagazaAdi",
    COUNT(*) AS MEHSUL_SAYI,
    SUM(CASE WHEN A.STATUS = 'Yüksək ehtiyat' THEN 1 ELSE 0 END)
        AS YUKSEK_EHTIYAT_SAYI,
    ROUND(SUM(A."EhtiyatDeyeriAZN"), 2) AS UMUMI_EHTIYAT_AZN,
    ROUND(SUM(
        CASE WHEN A.STATUS = 'Yüksək ehtiyat'
        THEN A."EhtiyatDeyeriAZN" ELSE 0 END
    ), 2) AS YUKSEK_EHTIYAT_DEYERI
FROM ANALIZ A
JOIN DIMMAGAZA M
    ON A."MagazaID" = M."MagazaID"
GROUP BY M."MagazaID", M."MagazaAdi"
ORDER BY YUKSEK_EHTIYAT_DEYERI DESC;


-- ---------------------------------------------------------------------
-- 04. ÇATDIRILMA VƏ ƏMƏLİYYAT GÖSTƏRİCİLƏRİ
-- ---------------------------------------------------------------------

WITH CATDIRILMA AS (
    SELECT
        "MagazaID",
        SUM("CatdirilmaSefleri") AS CATDIRILMA_SAYI,
        SUM("CatdirilanVahid") AS CATDIRILAN_VAHID,
        SUM("CemiMarsrutKM") AS UMUMI_MARSURT_KM,
        SUM("TexminiYanacaqXerciAZN") AS TEXMINI_YANACAQ_XERCI,
        ROUND(AVG("BirTerefliMesafeKM"), 2) AS ORTA_MESAFE_KM,
        ROUND(AVG("NeqliyyatIstifadeFaizi"), 2) AS NEQLIYYAT_ISTIFADE_FAIZI,
        ROUND(AVG("VaxtindaCatdirilmaFaizi"), 2) AS VAXTINDA_CATDIRILMA_FAIZI
    FROM FAKTCATDIRILMAAYLIQ
    GROUP BY "MagazaID"
),

LOGISTIKA AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS FAKTIKI_LOGISTIKA_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY "MagazaID"
)

SELECT
    M."MagazaID",
    M."MagazaAdi",

    C.CATDIRILMA_SAYI,
    C.CATDIRILAN_VAHID,
    C.UMUMI_MARSURT_KM,
    C.ORTA_MESAFE_KM,

    C.NEQLIYYAT_ISTIFADE_FAIZI,
    C.VAXTINDA_CATDIRILMA_FAIZI,

    ROUND(C.TEXMINI_YANACAQ_XERCI, 2) AS TEXMINI_YANACAQ_XERCI,

    ROUND(L.FAKTIKI_LOGISTIKA_XERCI, 2) AS FAKTIKI_LOGISTIKA_XERCI,

    ROUND(
        L.FAKTIKI_LOGISTIKA_XERCI /
        NULLIF(C.CATDIRILMA_SAYI, 0), 2
    ) AS BIR_CATDIRILMANIN_XERCI,

    ROUND(
        L.FAKTIKI_LOGISTIKA_XERCI /
        NULLIF(C.CATDIRILAN_VAHID, 0), 4
    ) AS BIR_VAHIDIN_CATDIRILMA_XERCI,

    ROUND(
        L.FAKTIKI_LOGISTIKA_XERCI /
        NULLIF(C.UMUMI_MARSURT_KM, 0), 2
    ) AS KM_BASINA_XERC

FROM DIMMAGAZA M

LEFT JOIN CATDIRILMA C
    ON M."MagazaID" = C."MagazaID"

LEFT JOIN LOGISTIKA L
    ON M."MagazaID" = L."MagazaID"

ORDER BY BIR_VAHIDIN_CATDIRILMA_XERCI DESC;






WITH YANACAQ AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS FAKTIKI_YANACAQ_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    WHERE "XercKateqoriyasi" = 'Yanacaq'
    GROUP BY "MagazaID"
),

CATDIRILMA AS (
    SELECT
        "MagazaID",
        SUM("CemiMarsrutKM") AS UMUMI_MARSURT_KM,
        SUM("CatdirilanVahid") AS CATDIRILAN_VAHID,
        SUM("CatdirilmaSefleri") AS CATDIRILMA_SAYI,
        ROUND(AVG("NeqliyyatIstifadeFaizi"), 2) AS NEQLIYYAT_ISTIFADE_FAIZI
    FROM FAKTCATDIRILMAAYLIQ
    GROUP BY "MagazaID"
)

SELECT
    M."MagazaID",
    M."MagazaAdi",
    Y.FAKTIKI_YANACAQ_XERCI,
    C.UMUMI_MARSURT_KM,
    C.CATDIRILAN_VAHID,
    C.NEQLIYYAT_ISTIFADE_FAIZI,

    ROUND(
        Y.FAKTIKI_YANACAQ_XERCI /
        NULLIF(C.UMUMI_MARSURT_KM, 0), 3
    ) AS KM_BASINA_YANACAQ_XERCI,

    ROUND(
        Y.FAKTIKI_YANACAQ_XERCI /
        NULLIF(C.CATDIRILAN_VAHID, 0), 4
    ) AS VAHID_BASINA_YANACAQ_XERCI

FROM DIMMAGAZA M

JOIN YANACAQ Y
    ON M."MagazaID" = Y."MagazaID"

JOIN CATDIRILMA C
    ON M."MagazaID" = C."MagazaID"

ORDER BY KM_BASINA_YANACAQ_XERCI DESC;






WITH YANACAQ AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS YANACAQ_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    WHERE "XercKateqoriyasi" = 'Yanacaq'
    GROUP BY "MagazaID"
),
CATDIRILMA AS (
    SELECT
        "MagazaID",
        SUM("CatdirilanVahid") AS CATDIRILAN_VAHID,
        SUM("CemiMarsrutKM") AS MARSRUT_KM,
        AVG("NeqliyyatIstifadeFaizi") AS ISTIFADE_FAIZI
    FROM FAKTCATDIRILMAAYLIQ
    GROUP BY "MagazaID"
),
ANALIZ AS (
    SELECT
        Y."MagazaID",
        C.ISTIFADE_FAIZI,
        Y.YANACAQ_XERCI / NULLIF(C.CATDIRILAN_VAHID, 0)
            AS YANACAQ_VAHID,
        Y.YANACAQ_XERCI / NULLIF(C.MARSRUT_KM, 0)
            AS YANACAQ_KM
    FROM YANACAQ Y
    JOIN CATDIRILMA C
        ON Y."MagazaID" = C."MagazaID"
)
SELECT
    ROUND(CORR(ISTIFADE_FAIZI, YANACAQ_VAHID), 4)
        AS ISTIFADE_VE_VAHID_XERCI_KORRELYASI,
    ROUND(CORR(ISTIFADE_FAIZI, YANACAQ_KM), 4)
        AS ISTIFADE_VE_KM_XERCI_KORRELYASI
FROM ANALIZ;

-- Mənbə fayldakı sorğu №28
WITH CATDIRILMA AS (
    SELECT
        "MagazaID",
        SUM("CatdirilmaSefleri") AS CATDIRILMA_SAYI
    FROM FAKTCATDIRILMAAYLIQ
    GROUP BY "MagazaID"
),
LOGISTIKA AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS LOGISTIKA_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY "MagazaID"
)
SELECT
    ROUND(
        CORR(C.CATDIRILMA_SAYI, L.LOGISTIKA_XERCI), 4
    ) AS CATDIRILMA_VE_LOGISTIKA_KORRELYASI
FROM CATDIRILMA C
JOIN LOGISTIKA L
    ON C."MagazaID" = L."MagazaID";


-- ---------------------------------------------------------------------
-- 05. LOGİSTİKA XƏRCLƏRİNİN STRUKTURU
-- ---------------------------------------------------------------------

SELECT
    "XercKateqoriyasi",
    COUNT(*) AS QEYD_SAYI,
    ROUND(SUM("FaktikiXercAZN"), 2) AS FAKTIKI_XERC,
    ROUND(
        SUM("FaktikiXercAZN") /
        SUM(SUM("FaktikiXercAZN")) OVER () * 100,
        2
    ) AS UMUMI_XERCDE_PAY_FAIZI,
    ROUND(AVG("FaktikiXercAZN"), 2) AS ORTA_AYLIQ_XERC
FROM FAKTLOGISTIKAXERCAYLIQ
GROUP BY "XercKateqoriyasi"
ORDER BY FAKTIKI_XERC DESC;


-- ---------------------------------------------------------------------
-- 06. BÜDCƏ NƏZARƏTİ
-- ---------------------------------------------------------------------

WITH FAKTIKI AS (
    SELECT
        SUM("FaktikiXercAZN") AS FAKTIKI_XERC
    FROM FAKTLOGISTIKAXERCAYLIQ
),
BUDCE AS (
    SELECT
        SUM("BudceXerciAZN") AS BUDCE_XERCI
    FROM FAKTLOGISTIKABUDCEAYLIQ
)
SELECT
    F.FAKTIKI_XERC,
    B.BUDCE_XERCI,
    ROUND(F.FAKTIKI_XERC - B.BUDCE_XERCI, 2) AS FERQ_AZN,
    ROUND(
        (F.FAKTIKI_XERC - B.BUDCE_XERCI)
        / NULLIF(B.BUDCE_XERCI, 0) * 100,
        2
    ) AS BUDCE_FERQI_FAIZ
FROM FAKTIKI F
CROSS JOIN BUDCE B;






WITH FAKTIKI AS (
    SELECT
        "XercKateqoriyasi",
        SUM("FaktikiXercAZN") AS FAKTIKI_XERC
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY "XercKateqoriyasi"
),
BUDCE AS (
    SELECT
        "XercKateqoriyasi",
        SUM("BudceXerciAZN") AS BUDCE_XERCI
    FROM FAKTLOGISTIKABUDCEAYLIQ
    GROUP BY "XercKateqoriyasi"
)
SELECT
    F."XercKateqoriyasi",
    F.FAKTIKI_XERC,
    B.BUDCE_XERCI,
    ROUND(F.FAKTIKI_XERC - B.BUDCE_XERCI, 2) AS FERQ_AZN,
    ROUND(
        (F.FAKTIKI_XERC - B.BUDCE_XERCI)
        / NULLIF(B.BUDCE_XERCI, 0) * 100,
        2
    ) AS FERQ_FAIZI
FROM FAKTIKI F
JOIN BUDCE B
    ON F."XercKateqoriyasi" = B."XercKateqoriyasi"
ORDER BY FERQ_AZN DESC;






WITH FAKTIKI AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS FAKTIKI_XERC
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY "MagazaID"
),
BUDCE AS (
    SELECT
        "MagazaID",
        SUM("BudceXerciAZN") AS BUDCE_XERCI
    FROM FAKTLOGISTIKABUDCEAYLIQ
    GROUP BY "MagazaID"
)
SELECT
    M."MagazaID",
    M."MagazaAdi",
    F.FAKTIKI_XERC,
    B.BUDCE_XERCI,
    ROUND(F.FAKTIKI_XERC - B.BUDCE_XERCI, 2) AS FERQ_AZN,
    ROUND(
        (F.FAKTIKI_XERC - B.BUDCE_XERCI)
        / NULLIF(B.BUDCE_XERCI, 0) * 100,
        2
    ) AS FERQ_FAIZI
FROM FAKTIKI F
JOIN BUDCE B
    ON F."MagazaID" = B."MagazaID"
JOIN DIMMAGAZA M
    ON F."MagazaID" = M."MagazaID"
ORDER BY FERQ_AZN DESC;

-- Mənbə fayldakı sorğu №32
WITH FAKTIKI AS (
    SELECT
        "AyBaslangici",
        SUM("FaktikiXercAZN") AS FAKTIKI_XERC
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY "AyBaslangici"
),
BUDCE AS (
    SELECT
        "AyBaslangici",
        SUM("BudceXerciAZN") AS BUDCE_XERCI
    FROM FAKTLOGISTIKABUDCEAYLIQ
    GROUP BY "AyBaslangici"
)
SELECT
    TO_CHAR(F."AyBaslangici", 'YYYY-MM') AS IL_AY,
    F.FAKTIKI_XERC,
    B.BUDCE_XERCI,
    ROUND(F.FAKTIKI_XERC - B.BUDCE_XERCI, 2) AS FERQ_AZN,
    ROUND(
        (F.FAKTIKI_XERC - B.BUDCE_XERCI)
        / NULLIF(B.BUDCE_XERCI, 0) * 100,
        2
    ) AS FERQ_FAIZI
FROM FAKTIKI F
JOIN BUDCE B
    ON F."AyBaslangici" = B."AyBaslangici"
ORDER BY F."AyBaslangici";


-- ---------------------------------------------------------------------
-- 07. SATIŞ VƏ LOGİSTİKA ƏLAQƏSİ
-- ---------------------------------------------------------------------

WITH LOGISTIKA AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS LOGISTIKA_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY "MagazaID"
),
SATIS AS (
    SELECT
        "MagazaID",
        SUM("XalisSatisAZN") AS UMUMI_SATIS
    FROM FAKTSATISAYLIQ
    GROUP BY "MagazaID"
),
BUDCE AS (
    SELECT
        "MagazaID",
        SUM("BudceXerciAZN") AS BUDCE_XERCI
    FROM FAKTLOGISTIKABUDCEAYLIQ
    GROUP BY "MagazaID"
),
CATDIRILMA AS (
    SELECT
        "MagazaID",
        SUM("CatdirilanVahid") AS CATDIRILAN_VAHID
    FROM FAKTCATDIRILMAAYLIQ
    GROUP BY "MagazaID"
)
SELECT
    M."MagazaID",
    M."MagazaAdi",
    ROUND(L.LOGISTIKA_XERCI, 2) AS LOGISTIKA_XERCI,
    ROUND(S.UMUMI_SATIS, 2) AS UMUMI_SATIS,
    ROUND(
        L.LOGISTIKA_XERCI / NULLIF(S.UMUMI_SATIS, 0) * 100,
        2
    ) AS XERC_SATIS_FAIZI,
    ROUND(L.LOGISTIKA_XERCI - B.BUDCE_XERCI, 2) AS BUDCE_FERQI,
    ROUND(
        L.LOGISTIKA_XERCI /
        NULLIF(C.CATDIRILAN_VAHID, 0),
        4
    ) AS XERC_VAHID
FROM DIMMAGAZA M
JOIN LOGISTIKA L
    ON M."MagazaID" = L."MagazaID"
JOIN SATIS S
    ON M."MagazaID" = S."MagazaID"
JOIN BUDCE B
    ON M."MagazaID" = B."MagazaID"
JOIN CATDIRILMA C
    ON M."MagazaID" = C."MagazaID"
ORDER BY XERC_SATIS_FAIZI DESC;






WITH SATIS AS (
    SELECT
        "MagazaID",
        SUM("XalisSatisAZN") AS UMUMI_SATIS
    FROM FAKTSATISAYLIQ
    GROUP BY "MagazaID"
),
LOGISTIKA AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS LOGISTIKA_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY "MagazaID"
)
SELECT
    M."MagazaID",
    M."MagazaAdi",
    ROUND(S.UMUMI_SATIS, 2) AS UMUMI_SATIS,
    ROUND(L.LOGISTIKA_XERCI, 2) AS LOGISTIKA_XERCI,
    ROUND(
        L.LOGISTIKA_XERCI / NULLIF(S.UMUMI_SATIS, 0) * 100,
        2
    ) AS LOGISTIKA_XERCI_SATIS_FAIZI
FROM DIMMAGAZA M
JOIN SATIS S
    ON M."MagazaID" = S."MagazaID"
JOIN LOGISTIKA L
    ON M."MagazaID" = L."MagazaID"
ORDER BY S.UMUMI_SATIS DESC;






WITH SATIS AS (
    SELECT
        "MagazaID",
        SUM("XalisSatisAZN") AS UMUMI_SATIS
    FROM FAKTSATISAYLIQ
    GROUP BY "MagazaID"
),
LOGISTIKA AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS LOGISTIKA_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY "MagazaID"
),
MAGAZA_ANALIZ AS (
    SELECT
        S."MagazaID",
        S.UMUMI_SATIS,
        L.LOGISTIKA_XERCI
    FROM SATIS S
    JOIN LOGISTIKA L
        ON S."MagazaID" = L."MagazaID"
)
SELECT
    COUNT(*) AS MAGAZA_SAYI,
    ROUND(
        CORR(UMUMI_SATIS, LOGISTIKA_XERCI),
        4
    ) AS KORRELYASIYA
FROM MAGAZA_ANALIZ;






WITH SATIS AS (
    SELECT
        "AyBaslangici",
        SUM("XalisSatisAZN") AS UMUMI_SATIS
    FROM FAKTSATISAYLIQ
    GROUP BY "AyBaslangici"
),
LOGISTIKA AS (
    SELECT
        "AyBaslangici",
        SUM("FaktikiXercAZN") AS LOGISTIKA_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    GROUP BY "AyBaslangici"
)
SELECT
    S."AyBaslangici",
    ROUND(S.UMUMI_SATIS, 2) AS UMUMI_SATIS,
    ROUND(L.LOGISTIKA_XERCI, 2) AS LOGISTIKA_XERCI,
    ROUND(
        L.LOGISTIKA_XERCI / NULLIF(S.UMUMI_SATIS, 0) * 100,
        2
    ) AS LOGISTIKA_SATIS_FAIZI
FROM SATIS S
JOIN LOGISTIKA L
    ON S."AyBaslangici" = L."AyBaslangici"
ORDER BY S."AyBaslangici";


-- ---------------------------------------------------------------------
-- 08. OPTİMALLAŞDIRMA VƏ QƏNAƏT İMKANLARI
-- ---------------------------------------------------------------------

SELECT
    "MagazaID",
    "XercKateqoriyasi",
    ROUND(SUM("FaktikiXercAZN"), 2) AS FAKTIKI_XERC,
    ROUND(
        SUM("FaktikiXercAZN") * 100 /
        SUM(SUM("FaktikiXercAZN")) OVER (
            PARTITION BY "MagazaID"
        ),
        2
    ) AS XERC_PAYI_FAIZ
FROM FAKTLOGISTIKAXERCAYLIQ
WHERE "MagazaID" IN (
    'MG032', 'MG068', 'MG047',
    'MG059', 'MG011', 'MG071'
)
GROUP BY
    "MagazaID",
    "XercKateqoriyasi"
ORDER BY
    "MagazaID",
    FAKTIKI_XERC DESC;






WITH YANACAQ AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS YANACAQ_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    WHERE "XercKateqoriyasi" = 'Yanacaq'
    GROUP BY "MagazaID"
),
CATDIRILMA AS (
    SELECT
        "MagazaID",
        SUM("CatdirilmaSefleri") AS CATDIRILMA_SAYI,
        SUM("CemiMarsrutKM") AS MARSRUT_KM,
        SUM("CatdirilanVahid") AS CATDIRILAN_VAHID,
        AVG("NeqliyyatIstifadeFaizi") AS ORTA_ISTIFADE_FAIZI
    FROM FAKTCATDIRILMAAYLIQ
    GROUP BY "MagazaID"
)
SELECT
    C."MagazaID",
    C.CATDIRILMA_SAYI,
    ROUND(C.MARSRUT_KM, 2) AS MARSRUT_KM,
    C.CATDIRILAN_VAHID,
    ROUND(C.ORTA_ISTIFADE_FAIZI, 2) AS ISTIFADE_FAIZI,
    ROUND(Y.YANACAQ_XERCI, 2) AS YANACAQ_XERCI,
    ROUND(Y.YANACAQ_XERCI / NULLIF(C.MARSRUT_KM, 0), 4)
        AS YANACAQ_XERCI_KM,
    ROUND(Y.YANACAQ_XERCI / NULLIF(C.CATDIRILAN_VAHID, 0), 4)
        AS YANACAQ_XERCI_VAHID
FROM CATDIRILMA C
JOIN YANACAQ Y
    ON C."MagazaID" = Y."MagazaID"
WHERE C."MagazaID" IN (
    'MG032', 'MG068', 'MG047',
    'MG059', 'MG011', 'MG071'
)
ORDER BY YANACAQ_XERCI_KM DESC;





WITH YANACAQ AS (
    SELECT
        "MagazaID",
        SUM("FaktikiXercAZN") AS YANACAQ_XERCI
    FROM FAKTLOGISTIKAXERCAYLIQ
    WHERE "XercKateqoriyasi" = 'Yanacaq'
    GROUP BY "MagazaID"
),
CATDIRILMA AS (
    SELECT
        "MagazaID",
        SUM("CemiMarsrutKM") AS MARSRUT_KM
    FROM FAKTCATDIRILMAAYLIQ
    GROUP BY "MagazaID"
),
GOSTERICI AS (
    SELECT
        Y."MagazaID",
        Y.YANACAQ_XERCI,
        C.MARSRUT_KM,
        Y.YANACAQ_XERCI / NULLIF(C.MARSRUT_KM, 0) AS XERC_KM
    FROM YANACAQ Y
    JOIN CATDIRILMA C
        ON Y."MagazaID" = C."MagazaID"
    WHERE Y."MagazaID" IN (
        'MG032', 'MG068', 'MG047',
        'MG059', 'MG011', 'MG071'
    )
)
SELECT
    "MagazaID",
    ROUND(XERC_KM, 4) AS FAKTIKI_XERC_KM,
    ROUND(MARSRUT_KM, 2) AS MARSRUT_KM,
    ROUND(
        GREATEST(0, XERC_KM - 0.4574) * MARSRUT_KM,
        2
    ) AS NEZERI_QENAET_AZN
FROM GOSTERICI
ORDER BY NEZERI_QENAET_AZN DESC;
