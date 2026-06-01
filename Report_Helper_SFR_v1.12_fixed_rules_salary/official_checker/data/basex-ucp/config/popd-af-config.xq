module namespace local = "config";

declare variable $local:docConfig as map(*) :=

map {
  "afDocs": map {
    "395": map {
      "checkWarningCode": 30,
      "afCode": "СЗВ-ТД",
      "checkCriticalCode": 50,
      "formats": map {
        "http://пф.рф/СЗВ-ТД/2020-09-26": map {
          "flk": map {
            "/XQuery/S_SZV-TD_2020-09-26/P_SZV-TD_2020-09-26.xquery": true(),
            "/XQuery/S_SZV-TD_2020-09-26/P_VSZL_Obschie_proverki.xquery": true(),
            "/XQuery/S_SZV-TD_2020-09-26/P_SCh.1.xquery": true(),
            "/XQuery/S_SZV-TD_2020-09-26/P_SZV-TD.xquery": true()
          },
          "xsd": map {
            "/Schemy/ETK/SZV-TD_2020-09-26.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "80290": map {
      "checkWarningCode": 30,
      "afCode": "ЕФС-1",
      "checkCriticalCode": 50,
      "formats": map {
        "http://пф.рф/ЕФС-1/2022-09-22": map {
          "flk": map {
            "/XQuery/S_EFS-1_2022-09-22/P_VSZL_Obschie_proverki.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_Lgotnyy_stazh.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_EFS-1.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_Territorialnye_usloviya.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_EFS-SZV-STAZh.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_EFS-OSS.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_Vyrabotka_v_chasach.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_EFS-SZV-TD.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_Vysluga_let.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_Vyrabotka_kalendarnaya.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_Osobye_usloviya_truda.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_EFS-DSV.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_EFS-DNP.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_Stazhevyy_period.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_EFS-SZPGos.xquery": true(),
            "/XQuery/S_EFS-1_2022-09-22/P_VSZL_FIO.xquery": true()
          },
          "xsd": map {
            "/Schemy/VS/Vchodyaschie/EFS-1_2022-09-22.xsd": true()
          }
        },
        "http://пф.рф/ЕФС-1/2024-01-01": map {
          "flk": map {
            "/XQuery/S_EFS-1_2024-01-01/P_Vyrabotka_kalendarnaya.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_Territorialnye_usloviya.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_EFS-1.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_EFS-SZV-STAZh.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_EFS-OSS.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_Stazhevyy_period.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_Vyrabotka_v_chasach.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_Vysluga_let.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_EFS-SZPGos.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_VSZL_FIO.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_Osobye_usloviya_truda.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_EFS-DSV.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_EFS-DNP.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_VSZL_Obschie_proverki.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_Lgotnyy_stazh.xquery": true(),
            "/XQuery/S_EFS-1_2024-01-01/P_EFS-SZV-TD.xquery": true()
          },
          "xsd": map {
            "/Schemy/VS/Vchodyaschie/EFS-1_2024-01-01.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "420": map {
      "afCode": "ОДВ-1",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/ВС/ОДВ-1/2017-12-25": map {
          "flk": map {
            "/XQuery/S_ODV-1_2017-12-25/P_OIS2017.xquery": true(),
            "/XQuery/S_ODV-1_2017-12-25/P_ODV-1_Razdel_5.xquery": true(),
            "/XQuery/S_ODV-1_2017-12-25/P_ODV-1.xquery": true(),
            "/XQuery/S_ODV-1_2017-12-25/P_Otchetnyy_period_IS2017.xquery": true(),
            "/XQuery/S_ODV-1_2017-12-25/P_VSZL_Obschie_proverki.xquery": true()
          },
          "xsd": map {
            "/Schemy/VS/Vchodyaschie/IS2017/ODV-1_2017-12-25.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "101": map {
      "checkWarningCode": 10,
      "afCode": "АДВ-1",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/АДВ-1/2022-03-23": map {
          "flk": map {
            "/XQuery/S_ADV-1_2022-03-23/P_Data_osobaya.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_VSZL_Dokument_udostoveryayuschiy_lichnost.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_VSZL_FIO.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_Mesto_rozhdeniya.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_Adres_obschiy.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_Anketa_zaregistrirovannogo_litsa.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_Adres_grazhdanina.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_ZZL.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_Aktovaya_zapis.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_Data_rozhdeniya.xquery": true(),
            "/XQuery/S_ADV-1_2022-03-23/P_VSZL_Obschie_proverki.xquery": true()
          },
          "xsd": map {
            "/Schemy/VZL/Vchodyaschie/ADV-1_2022-03-23.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "102": map {
      "checkWarningCode": 10,
      "afCode": "АДВ-2",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/АДВ-2/2022-02-23": map {
          "flk": map {
            "/XQuery/S_ADV-2_2022-02-23/P_Data_osobaya.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_VSZL_Dokument_udostoveryayuschiy_lichnost.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_VSZL_FIO.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_ADV-2.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_Mesto_rozhdeniya.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_Adres_obschiy.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_Anketa_zaregistrirovannogo_litsa.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_Adres_grazhdanina.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_ZZL.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_Aktovaya_zapis.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_Data_rozhdeniya.xquery": true(),
            "/XQuery/S_ADV-2_2022-02-23/P_VSZL_Obschie_proverki.xquery": true()
          },
          "xsd": map {
            "/Schemy/VZL/Vchodyaschie/ADV-2_2022-02-23.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "103": map {
      "checkWarningCode": 10,
      "afCode": "АДВ-3",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/АДВ-3/2022-03-23": map {
          "flk": map {
            "/XQuery/S_ADV-3_2022-03-23/P_Data_osobaya.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_VSZL_FIO.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_VSZL_Dokument_udostoveryayuschiy_lichnost.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_Mesto_rozhdeniya.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_Anketa_zaregistrirovannogo_litsa.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_Adres_obschiy.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_Adres_grazhdanina.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_Aktovaya_zapis.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_ZZL.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_Data_rozhdeniya.xquery": true(),
            "/XQuery/S_ADV-3_2022-03-23/P_VSZL_Obschie_proverki.xquery": true()
          },
          "xsd": map {
            "/Schemy/VZL/Vchodyaschie/ADV-3_2022-03-23.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "80033": map {
      "afCode": "УПУП",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/УПУП/2020-02-03": map {
          "flk": (),
          "xsd": map {
            "/Schemy/VS/EDO/UPUP_2020-02-03.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "415": map {
      "afCode": "СЗВ-М",
      "checkCriticalCode": 50,
      "formats": map {
        "http://пф.рф/ВС/СЗВ-М/2017-01-01": map {
          "flk": map {
            "/XQuery/S_SZV-M_2017-01-01/P_VSZL_Obschie_proverki.xquery": true(),
            "/XQuery/S_SZV-M_2017-01-01/P_OIS2017.xquery": true(),
            "/XQuery/S_SZV-M_2017-01-01/P_SCh.1.xquery": true(),
            "/XQuery/S_SZV-M_2017-01-01/P_VSZL_FIO.xquery": true(),
            "/XQuery/S_SZV-M_2017-01-01/P_SZV-M.xquery": true()
          },
          "xsd": map {
            "/Schemy/VS/Vchodyaschie/SZV-M_2017-01-01.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "80034": map {
      "afCode": "УПРУП",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/УПРУП/2020-02-03": map {
          "flk": (),
          "xsd": map {
            "/Schemy/VS/EDO/UPRUP_2020-02-03.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "417": map {
      "afCode": "СЗВ-СТАЖ",
      "checkCriticalCode": 50,
      "formats": map {
        "http://пф.рф/СЗВ-СТАЖ/2020-08-10": map {
          "flk": map {
            "/XQuery/S_SZV-STAZh_2020-08-10/P_Stazhevyy_period_2017-05-01.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_Lgotnyy_stazh.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_OIS2017.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_VSZL_FIO.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_SZV-STAZh_2018-01-29.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_Territorialnye_usloviya.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_Vyrabotka_v_chasach.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_Ischislyaemyy_stazh.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_SZV-STAZh.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_ODV-1_Razdel_5.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_Vysluga_let.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_SZV-STAZh_2017-05-01.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_Osobye_usloviya_truda.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_ODV-1.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_Vyrabotka_kalendarnaya.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_VSZL_Obschie_proverki.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_Stazhevyy_period.xquery": true(),
            "/XQuery/S_SZV-STAZh_2020-08-10/P_ODV-1_2017-12-25.xquery": true()
          },
          "xsd": map {
            "/Schemy/VS/Vchodyaschie/IS2017/SZV-STAZh_2020-08-10.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "418": map {
      "afCode": "СЗВ-ИСХ",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/ВС/СЗВ-ИСХ/2018-11-20": map {
          "flk": map {
            "/XQuery/S_SZV-ISCh_2018-11-20/P_VSZL_Obschie_proverki.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Otchetnyy_period_IS2017.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Stazhevyy_period_2017-05-01.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_OIS2017.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Lgotnyy_stazh.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_ODV-1_Razdel_5.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_SZV-ISCh.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_SZV-ISCh_2018-02-13.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Territorialnye_usloviya.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_SZV-ISCh_2017-05-01.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Vyrabotka_v_chasach.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Ischislyaemyy_stazh.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Vysluga_let.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Vyrabotka_kalendarnaya.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Osobye_usloviya_truda.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Stazhevyy_period.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_ODV-1_2017-12-25.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_VSZL_FIO.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_ODV-1.xquery": true(),
            "/XQuery/S_SZV-ISCh_2018-11-20/P_Otchetnyy_period_IS2017_2022-01-11.xquery": true()
          },
          "xsd": map {
            "/Schemy/VS/Vchodyaschie/IS2017/SZV-ISCh_2018-11-20.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "80311": map {
      "checkWarningCode": 30,
      "afCode": "СЗВ-ДСО",
      "checkCriticalCode": 50,
      "formats": map {
        "http://пф.рф/СЗВ-ДСО/2022-07-08": map {
          "flk": map {
            "/XQuery/S_SZV-DSO_2022-07-08/P_SZV-DSO_2022-07-08.xquery": true()
          },
          "xsd": map {
            "/Schemy/VS/Vchodyaschie/SZV-DSO_2022-07-08.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "419": map {
      "afCode": "СЗВ-КОРР",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/СЗВ-КОРР/2020-08-10": map {
          "flk": map {
            "/XQuery/S_SZV-KORR_2020-08-10/P_ODV-1.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_ODV-1_Razdel_5.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Otchetnyy_period_IS2017.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_VSZL_Obschie_proverki.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_SZV-KORR_2018-02-01.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Stazhevyy_period_2017-05-01.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Lgotnyy_stazh.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_OIS2017.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Vyrabotka_kalendarnaya.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Territorialnye_usloviya.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_SZV-KORR.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Stazhevyy_period.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_ODV-1_2017-12-25.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Vyrabotka_v_chasach.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Ischislyaemyy_stazh.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_VSZL_FIO.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Vysluga_let.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Otchetnyy_period_IS2017_2022-01-11.xquery": true(),
            "/XQuery/S_SZV-KORR_2020-08-10/P_Osobye_usloviya_truda.xquery": true()
          },
          "xsd": map {
            "/Schemy/VS/Vchodyaschie/IS2017/SZV-KORR_2020-08-10.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "80027": map {
      "afCode": "ЗПЭД",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/ЗПЭД/2020-02-11": map {
          "flk": (),
          "xsd": map {
            "/Schemy/VS/EDO/ZPED_2020-02-11.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    },
    "80028": map {
      "afCode": "ЗОЭД",
      "checkCriticalCode": 30,
      "formats": map {
        "http://пф.рф/ЗОЭД/2020-02-04": map {
          "flk": (),
          "xsd": map {
            "/Schemy/VS/EDO/ZOED_2020-02-04.xsd": true()
          }
        }
      },
      "keyXpath": "namespace-uri(/*:ЭДПФР)"
    }
  },
  "dictFile": "/Spravochniki/Spravochniki.xml",
  "afVersion": "АФ.2.97д",
  "afDate": "2025-05-05"
}
;