module namespace local = "af1Config";

declare variable $local:af1Config as map(*) :=

map {
  "afDocs": map {
    "101": map {
      "checkWarningCode": 10,
      "checks": map {
        "flk": map {
          "../AF1/XQuery/S_ADV-1/P_KSF.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Data_osobaya.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_ADV-1-3.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Adres_obschiy_F.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_SCh.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Mesto_rozhdeniya.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Sistemnye_proverki.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_ADV-1.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Programma_podgotovki_dannych.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Anketa.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Organizatsiya.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Obschie_proverki.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_FIO.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Dokument_udostoveryayuschiy_lichnost.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Sostav_dokumentov.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Adres_obschiy_R.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Numeratsiya.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Data_rozhdeniya.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Vchodyaschiy_dokument.xquery": true(),
          "../AF1/XQuery/S_ADV-1/P_Nomer_pachki_vneshniy.xquery": true()
        },
        "xsd": map {
          "../AF1/Schemy/VZL/Vchodyaschie/ADV-1.xsd": true()
        }
      },
      "afCode": "АДВ-1",
      "encoding": "windows-1251",
      "checkCriticalCode": 30,
      "keyXpath": "//*[local-name() = 'АНКЕТА_ЗЛ']",
      "afType": "1"
    },
    "201": map {
      "checkWarningCode": 10,
      "checks": map {
        "flk": map {
          "../AF1/XQuery/S_DSV-1/P_Sostav_dokumentov.xquery": true(),
          "../AF1/XQuery/S_DSV-1/P_Numeratsiya.xquery": true(),
          "../AF1/XQuery/S_DSV-1/P_Vchodyaschiy_dokument.xquery": true(),
          "../AF1/XQuery/S_DSV-1/P_Nomer_pachki_vneshniy.xquery": true(),
          "../AF1/XQuery/S_DSV-1/PP_Obschie_proverki.xquery": true(),
          "../AF1/XQuery/S_DSV-1/P_KSF.xquery": true(),
          "../AF1/XQuery/S_DSV-1/P_SCh.xquery": true(),
          "../AF1/XQuery/S_DSV-1/PP_FIO.xquery": true(),
          "../AF1/XQuery/S_DSV-1/P_Sistemnye_proverki.xquery": true(),
          "../AF1/XQuery/S_DSV-1/PP_Adres_obschiy_R.xquery": true(),
          "../AF1/XQuery/S_DSV-1/P_DSV-1.xquery": true()
        },
        "xsd": map {
          "../AF1/Schemy/VZL/Vchodyaschie/DSV-1.xsd": true()
        }
      },
      "afCode": "ДСВ-1",
      "encoding": "windows-1251",
      "checkCriticalCode": 30,
      "keyXpath": "//*[local-name() = 'ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ']",
      "afType": "1"
    },
    "102": map {
      "checkWarningCode": 10,
      "checks": map {
        "flk": map {
          "../AF1/XQuery/S_ADV-2/PP_FIO.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_ADV-2.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_SCh.xquery": true(),
          "../AF1/XQuery/S_ADV-2/PP_Dokument_udostoveryayuschiy_lichnost.xquery": true(),
          "../AF1/XQuery/S_ADV-2/PP_Adres_obschiy_R.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_Sistemnye_proverki.xquery": true(),
          "../AF1/XQuery/S_ADV-2/PP_Data_rozhdeniya.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_Programma_podgotovki_dannych.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_Organizatsiya.xquery": true(),
          "../AF1/XQuery/S_ADV-2/PP_Data_osobaya.xquery": true(),
          "../AF1/XQuery/S_ADV-2/PP_Adres_obschiy_F.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_Sostav_dokumentov.xquery": true(),
          "../AF1/XQuery/S_ADV-2/PP_Mesto_rozhdeniya.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_Numeratsiya.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_Vchodyaschiy_dokument.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_Nomer_pachki_vneshniy.xquery": true(),
          "../AF1/XQuery/S_ADV-2/PP_Obschie_proverki.xquery": true(),
          "../AF1/XQuery/S_ADV-2/P_KSF.xquery": true()
        },
        "xsd": map {
          "../AF1/Schemy/VZL/Vchodyaschie/ADV-2.xsd": true()
        }
      },
      "afCode": "АДВ-2",
      "encoding": "windows-1251",
      "checkCriticalCode": 30,
      "keyXpath": "//*[local-name() = 'ЗАЯВЛЕНИЕ_ОБ_ОБМЕНЕ']",
      "afType": "1"
    },
    "103": map {
      "checkWarningCode": 10,
      "checks": map {
        "flk": map {
          "../AF1/XQuery/S_ADV-3/PP_FIO.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_ADV-3.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_SCh.xquery": true(),
          "../AF1/XQuery/S_ADV-3/PP_Dokument_udostoveryayuschiy_lichnost.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_Sistemnye_proverki.xquery": true(),
          "../AF1/XQuery/S_ADV-3/PP_Adres_obschiy_R.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_Organizatsiya.xquery": true(),
          "../AF1/XQuery/S_ADV-3/PP_Data_rozhdeniya.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_Programma_podgotovki_dannych.xquery": true(),
          "../AF1/XQuery/S_ADV-3/PP_Data_osobaya.xquery": true(),
          "../AF1/XQuery/S_ADV-3/PP_Adres_obschiy_F.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_Sostav_dokumentov.xquery": true(),
          "../AF1/XQuery/S_ADV-3/PP_Mesto_rozhdeniya.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_Numeratsiya.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_Vchodyaschiy_dokument.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_Nomer_pachki_vneshniy.xquery": true(),
          "../AF1/XQuery/S_ADV-3/PP_Obschie_proverki.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_KSF.xquery": true(),
          "../AF1/XQuery/S_ADV-3/P_ADV-1-3.xquery": true()
        },
        "xsd": map {
          "../AF1/Schemy/VZL/Vchodyaschie/ADV-3.xsd": true()
        }
      },
      "afCode": "АДВ-3",
      "encoding": "windows-1251",
      "checkCriticalCode": 30,
      "keyXpath": "//*[local-name() = 'ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ']",
      "afType": "1"
    },
    "501": map {
      "checkWarningCode": 10,
      "checks": map {
        "flk": map {
          "../AF1/XQuery/S_DSV-3/P_Vchodyaschiy_dokument.xquery": true(),
          "../AF1/XQuery/S_DSV-3/PP_Obschie_proverki.xquery": true(),
          "../AF1/XQuery/S_DSV-3/P_KSF.xquery": true(),
          "../AF1/XQuery/S_DSV-3/P_SCh.xquery": true(),
          "../AF1/XQuery/S_DSV-3/P_Organizatsiya.xquery": true(),
          "../AF1/XQuery/S_DSV-3/PP_FIO.xquery": true(),
          "../AF1/XQuery/S_DSV-3/P_DSV-3.xquery": true(),
          "../AF1/XQuery/S_DSV-3/PB_FIO.xquery": true(),
          "../AF1/XQuery/S_DSV-3/PB_RSV.xquery": true(),
          "../AF1/XQuery/S_DSV-3/P_Sistemnye_proverki.xquery": true()
        },
        "xsd": map {
          "../AF1/Schemy/VS/Vchodyaschie/PU/DSV-3.xsd": true()
        }
      },
      "afCode": "ДСВ-3",
      "encoding": "windows-1251",
      "checkCriticalCode": 30,
      "keyXpath": "//*[local-name() = 'РЕЕСТР_ДСВ_РАБОТОДАТЕЛЬ']",
      "afType": "1"
    },
    "902": map {
      "checkWarningCode": 10,
      "checks": map {
        "flk": map {
          "../AF1/XQuery/S_SZV-K/PP_Period_raboty.xquery": true(),
          "../AF1/XQuery/S_SZV-K/P_Vchodyaschiy_dokument.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_Obschie_proverki.xquery": true(),
          "../AF1/XQuery/S_SZV-K/P_KSF.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_Osobennosti_ucheta.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_Territorialnye_usloviya.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_Vyrabotka_v_chasach.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_Ischislyaemyy_stazh.xquery": true(),
          "../AF1/XQuery/S_SZV-K/P_SCh.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_Vysluga_let.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_Vyrabotka_kalendarnaya.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_Osobye_usloviya_truda.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_FIO.xquery": true(),
          "../AF1/XQuery/S_SZV-K/P_SZV-K.xquery": true(),
          "../AF1/XQuery/S_SZV-K/PP_Data_osobaya.xquery": true()
        },
        "xsd": map {
          "../AF1/Schemy/VS/Vchodyaschie/PU/IS/SZV-K_2006-07-31.xsd": true()
        }
      },
      "afCode": "СЗВ-К",
      "encoding": "windows-1251",
      "checkCriticalCode": 30,
      "keyXpath": "//*[local-name() = 'КОНВЕРТАЦИЯ']",
      "afType": "1"
    }
  },
  "afVersion": "АФ.1.39д",
  "afDate": "2024-11-01"
}
;