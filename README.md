<div align="center">

# Paradox-Dota-AI

**Boty dlya Dota 2, kotorye igrayut kak lyudi, a ne kak skripty.**

[![Version](https://img.shields.io/badge/version-0.1.0-2ea44f)](bots/FuncLib/systems/version.lua)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Realizm - Dinamicheskaya adaptaciya - Optimizaciya

</div>

---

> **Vazhno:** Eto **polnostyu novyj proekt**, napisannyj s nulya. My obnulili versiyu do **0.1.0**, chtoby nachat s chistoj arhitektury, svobodnoj ot naslediya i tekhnicheskih ogranichenij predydushchih iteracij.

Zabudte o predskazuemyh algoritmah i chiterskih botah. **Paradox-Dota-AI v0.1.0** — eto fundamentalno pererabotannyj skript, sozdannyj dlya maksimalno tochnoj imitacii povedeniya realnyh igrokov. 

My stroim proekt na tryoh nezyblemyh stolpah:

## 1. Beskompromissnyj realizm
Logika postroena na vzveshennyh veroyatnostnyh algoritmah (Weighted Randomization), imitiruyushchih chelovecheskij faktor:
- **Reakciya i mikrokontrol:** Namerennaya zaderzhka reakcii, imitiruyushchaya chelovecheskoe vremya otklika.
- **Oshibki i nepredskazuemost:** V zavisimosti ot urovnya slozhnosti boty mogut promahivat'sya skillami ili prinimat neidealnye resheniya.

## 2. Dinamicheskaya adaptaciya
- **Umnyj draft:** Analiz silnyh i slabyh storon pikov protivnika.
- **Adaptivnaya zakupka:** Izmenenie poryadka pokupki predmetov v realnom vremeni.
- **Masshtabiruemaya slozhnost:** Ot passivnogo farma na Easy do idealnogo makroplanirovaniya na Hard/Unfair.

## 3. Zhyostkaya optimizaciya koda
- **Optimizirovannye vyzovy API:** Minim izaciya tyazhelyh proverok v kazhdom tike.
- **Otsutstvie utechek pamyati:** Stabilnost pri matchah 60+ minut.
- **Stabilnyj FPS:** Net prosadok proizvoditelnosti dazhe na slabyh PK.

---

## Ustanovka

1. Sklonirujte repository (sm. ssylku v opisanii).
2. Skopirujte papku bots/ v <Steam>/steamapps/common/dota 2 beta/game/dota/scripts/vscripts/ ili sozdayte simvolicheskuyu ssylku.
3. Sozdayte **Custom Lobby** s serverom **Local Host**. Boty budut imet suffiks **.Paradox**.

---

## Komandy v chate

| Komanda | Opisanie |
| --- | --- |
| `!pos X` | Pomenyatsya rolyu s botom |
| `!pick HERO` | Piknut geroya botu |
| `!ban HERO` | Zabanit geroya |
| `!sp XX` | Yazyk botov: en, zh, ru, ja |

---

## Struktura repository

- bots/                            
  - hero_selection.lua           
  - bot_generic.lua              
  - ability_item_usage_generic.lua  
  - item_purchase_generic.lua    
  - mode_*_generic.lua           
  - BotsLib/                     
  - FuncLib/                     
    - general_utils/           
    - data/                    
    - systems/                 
    - hero/                    
  - FretBots/                    
  - Buff/                        
  - Customize/                   
  - ts_libs/                     
  - disabled/                    

---

## Licenziya

Proekt rasprostranyaetsya pod licenziej **MIT**. Eto nezavisimaya razrabotka.
