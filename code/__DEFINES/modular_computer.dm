/**
 * can_run_on_flags bitflags
 * Used by programs to tell what type of ModPC it can run on.
 * Everything a program can run on needs valid icons for each individual one.
 */
///Runs on everything.
#define PROGRAM_ALL ALL
///Can run on Modular PC Consoles
#define PROGRAM_CONSOLE (1<<0)
///Can run on Laptops.
#define PROGRAM_LAPTOP (1<<1)
///Can run on PDAs.
#define PROGRAM_PDA (1<<2)

/**
 * program_flags
 * Used by programs to tell the ModPC any special functions it has.
 */
///If the program requires NTNet to be online for it to work.
#define PROGRAM_REQUIRES_NTNET (1<<0)
///The program can be downloaded from the default NTNet downloader store.
#define PROGRAM_ON_NTNET_STORE (1<<1)
///The program can only be downloaded from the Syndinet store, usually nukie/emagged pda.
#define PROGRAM_ON_SYNDINET_STORE (1<<2)
///The program is unique and will delete itself upon being transferred to ensure only one copy exists.
#define PROGRAM_UNIQUE_COPY (1<<3)
///The program is a header and will show up at the top of the ModPC's UI.
#define PROGRAM_HEADER (1<<4)
///The circuit ports of this program can be triggered even if the program is not open
#define PROGRAM_CIRCUITS_RUN_WHEN_CLOSED (1<<5)

//Program categories
#define PROGRAM_CATEGORY_DEVICE "Устройство"
#define PROGRAM_CATEGORY_EQUIPMENT "Оборудование"
#define PROGRAM_CATEGORY_GAMES "Игры"
#define PROGRAM_CATEGORY_SECURITY "Записи"
#define PROGRAM_CATEGORY_ENGINEERING "Инженерия"
#define PROGRAM_CATEGORY_SUPPLY "Снабжение"
#define PROGRAM_CATEGORY_SCIENCE "Наука"
#define PROGRAM_CATEGORY_SERVICE "Сервис"

///The default amount a program should take in cell use.
#define PROGRAM_BASIC_CELL_USE 2 WATTS

/**
 * NTNet transfer speeds, used when downloading/uploading a file/program.
 * The define is how fast it will download an app every program's process_tick.
 */
///Used for wireless devices with low signal.
#define NTNETSPEED_LOWSIGNAL 0.5
///Used for wireless devices with high signal.
#define NTNETSPEED_HIGHSIGNAL 1
///Used for laptops with a high signal, or computers, which is connected regardless of z level.
#define NTNETSPEED_ETHERNET 2

/**
 * NTNet connection signals
 * Used to calculate the defines above from NTNet Downloader, this is how
 * good a ModPC's signal is.
 */
///When you're away from the station/mining base and not on a console, you can't access the internet.
#define NTNET_NO_SIGNAL 0
///Low signal, so away from the station, but still connected
#define NTNET_LOW_SIGNAL 1
///On station with good signal.
#define NTNET_GOOD_SIGNAL 2
///Using a Computer or Laptop with good signal, ethernet-connected.
#define NTNET_ETHERNET_SIGNAL 3
#define PDA_THEME_NTOS "ntos"
