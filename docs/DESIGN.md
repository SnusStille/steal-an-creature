# Bloomwake · konstruktion och design

## Spelarens beslut

Här stjäl spelaren från väktarna. Andra spelares samlingar är fredade. Den centrala avvägningen är när man vågar lämna bron, använda sin spurt eller hjälpa en annan löpare. Spelet visar vilken art boet innehåller. Sällsyntheten är en klassificering. En lyckad återkomst ger alltid den angivna arten. Det finns åtta definierade nivåer, varav sju används.

Riktningen för Emerald Forest är mintgröna vägmarkeringar, mörka turkosgröna skuggor och gyllene trygghetsmarkörer. Ett blommande träd och ett vattenfall markerar bortre kanten. Crystal Caverns har svala kristaller och ett öppet valv. Forgotten Jungle känns igen på solskivan och terrasserna. Ljus och färgskiftningar beräknas lokalt. Det gemensamma evenemanget syns som gyllene pollen. Reduced motion stänger av pollen, gungande porträtt, dygnsväxling och meddelanderörelse.

## Kodkarta

| Del | Ansvar |
| --- | --- |
| tools/World.luau, Flower.luau | Bygger redigerbar geometri, ljus, landmärken, promptar och spawn i förväg. Nodes strömmas permanent, övriga delar får strömmas normalt. |
| src/shared/Catalog.luau | Stabila art-ID:n, områden, priser, förmågor, uppdragsmål och schema. Lägg till nya ID:n i slutet. Flytta aldrig en sparad arts index. |
| src/shared/Glyphs.luau | Originalporträtt. Sammanhängande pixlar blir rektanglar som återanvänds i lokala mallar. |
| src/server/Main.server.luau | Spelaranslutning, sex tillfälliga tomter, serverklocka, positioner, promptar och replikerade attribut. |
| Rules, Expedition | Icke-väntande regler för ägg, köp, utveckling, flygande förföljare, förmågor, sigill, rörelsebudget och assistans. |
| Firefly | Efter tredje ljuset startar ett personligt tidslopp vid lyan. Servern mäter passagerna efter ordinarie rörelsekontroll. Endast bästa tid i tiondelar sparas i det valfria fältet firefly. Omspel påverkar varken ekonomi eller band. |
| Route, Scenery | Kompassen väljer en väg via fristadens broar. Varje klient visar sina egna eldflugor och aktiva ljus. |
| Titan, Exchange | Deltagarbelöningar per tidsfönster och tidsbegränsade DNA-byten. |
| Profiles, Session | Studio-minne, DataStore, profillås, formatvalidering och omförsök. |
| src/client | HUD och journal, handkontroll, kompass, färg, partiklar, följeslagare och väktarmasker. |

Servern behandlar rörelse och jakt ungefär tio gånger per sekund. En väktare flyger rakt mot bäraren och accelererar. Spelaren kan inte gömma sig bakom träd. Spelaren har 35 sekunder på sig. En återkomst kontrolleras mot minsta restid, senaste observerade position och tillåten hastighet. Roblox-klienten simulerar fortfarande karaktärsfysik. Kontroll av förflyttning över tid begränsar stora hopp, men verifierar inte varje kollision eller hela vägen över bron.

Klienten skickar ett kommando och högst ett relevant argument via Action. Update skickar privata ögonblicksbilder. Servern beräknar kostnad, belöning och förmåga, kontrollerar avstånd till bon och sigill samt begränsar anrop till fyra per sekund med en startbuffert på åtta. Tomtens utseende, följeslagare, väktare och bon syns för andra. Hela spelarprofilen sänds bara till ägaren.

## Spelbalans och sparning

- Nya arter ger 15 nektar, återbesök ger 6 och ett starkare band. Inkomst per tio sekunder är summan av alla stadier multiplicerad med 1 + habitatnivå, plus eventuell Bloom-bonus. Ingen intjäning offline.
- Adult kostar 25. Ascended kostar 80 och kräver band 2 för vanliga arter. Band 3 låser upp en rosa aura. Hybriden har ett eget undantag från bandkravet och saknar upprepade kläckningar. Utveckling förstärker följeslagarens förmåga och ändrar porträttets storlek och ram.
- Första rundan kan finansiera ett par stövlar. Habitat ökar intäkterna och tänder kristaller på tomten. Lantern ändrar tomtens yta. Nektar har ett tak på en miljard. Slutekonomin behöver balanseras med riktiga spelsessioner.
- DataStore Bloomwake_v1 använder nyckeln u följd av UserId. UpdateAsync binder profilen till ett unikt lås i 150 sekunder. Autosparning sker ungefär var 45:e sekund. En kopia sparas medan spelet fortsätter. Varje skrivning måste fortfarande äga låset. Vid okänd profilversion, misslyckad läsning eller aktivt främmande lås nekas inloggning. Tre misslyckade skrivförsök ger ett nytt försök efter tio sekunder under pågående session. Vid utgånget lås avslutas sessionen. En serverkrasch eller ett långvarigt avbrott kan förlora framsteg sedan senaste sparning.
- Handeln är en serverlokal växling av de senaste gratisproven. En sökning gäller i 120 sekunder och en match i 60. Båda bekräftar samma matchnummer. Att lämna fristaden, avbryta eller koppla från avslutar matchen. Båda proven konsumeras i en enda operation i minnet. De två bandökningarna sparas i separata profiler och kan vid haveri sparas vid olika tidpunkter. Ingen handel med bestående äganderätt eller valuta erbjuds.

## Mossy Bushfox och ljusspåret

Speldata i assets/bushfox/Bushfox.bfx läggs in av tools/Embed.luau som hexkodade StringValue-block i ReplicatedStorage.Bushfox. Varje klient skapar högst en gemensam grundmesh ur datan. BushfoxMesh.luau sköter avkodning, färger, bindpose, vikter och rörelsesampling. Bushfox.luau styr lokala figurer och visningen i journalen. Den begränsar uppdateringsfrekvens och avstånd. De tre utvecklingsstadierna ger olika storlek och Fleet-styrka. Rose aura markerar den utrustade följeslagaren.

Guide vid start, Burrow vid det andra boet och Ember1–3 är fasta objekt i platsen. Skyddet på servern kontrollerar avstånd, utrustad art, ordning och pågående jakt. Ett nytt valfritt profilfält trail lagrar antalet hittade ljus. Gammal version 1-data utan fältet läses som noll. Sista ljuset ger 40 nektar och ett extra band. Nästa spurt laddar en sekund snabbare när Bushfox är utrustad. Förmågan fungerar även med 2D-grafik.

## Nästa etapp

1. Verifiera med Studio och riktig mobil. Mät bildtid, minne, laddning och nätverk vid sex samtidiga jakter. Kontrollera läsbarheten hos små touchknappar och kamerans sikt vid landmärken. Justera rörelsetoleransen med realistisk latens.
2. Granska Mossy Bushfox i en privat Studio-plats. Jämför tassar, ögon och svans med referensbilderna i assets/bushfox/previews. Använd samma testkrav för Sporeling Frog, Bark Golem, Flora Griffin, Ancient Antler och Emerald Stalker innan de får egna 3D-versioner.
3. Utöka fångstmetoder, miljöljud, väder och habitatbyggande. Bloom Titan är nu ett gemensamt kläckningsmål. En framtida fysisk boss behöver telegraferade attacker och deltagartester. Riddjur, separata individvärden, bestående tomtbyggen och handel med permanenta varelser ingår inte i denna version.
4. Vänta med Frozen Kingdom, Inferno Valley, Sky Islands och The Void tills de första tre områdena håller på mobil. Undvik betalda slumputfall och tidsstraff. Ingen betalningskod är aktiverad.
