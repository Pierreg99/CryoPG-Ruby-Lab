require "json"
module CryoPG
  module Software
    module Registry
      TOOLS = JSON.parse(<<~'JSON').freeze
        {
          "tasks": {
            "en": "Task Manager",
            "de": "Aufgabenmanager",
            "usage": "add TITLE [DATE] | list | done ID | delete ID",
            "web": true,
            "actions": {
              "add": [
                1,
                2
              ],
              "list": [
                0
              ],
              "done": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "notes": {
            "en": "Notes Manager",
            "de": "Notizen",
            "usage": "add TITLE BODY | list | search QUERY | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "search": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "inventory": {
            "en": "Inventory",
            "de": "Lager",
            "usage": "add NAME QUANTITY PRICE | list | adjust ID DELTA | total | delete ID",
            "web": true,
            "actions": {
              "add": [
                3
              ],
              "list": [
                0
              ],
              "adjust": [
                2
              ],
              "total": [
                0
              ],
              "delete": [
                1
              ]
            }
          },
          "budget": {
            "en": "Budget Ledger",
            "de": "Haushaltsbuch",
            "usage": "add CATEGORY AMOUNT DATE | list | report MONTH | delete ID",
            "web": true,
            "actions": {
              "add": [
                3
              ],
              "list": [
                0
              ],
              "report": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "integrity": {
            "en": "Integrity",
            "de": "Dateiintegrität",
            "usage": "create DIR | verify DIR MANIFEST",
            "web": false,
            "actions": {
              "create": [
                1
              ],
              "verify": [
                2
              ]
            }
          },
          "csv": {
            "en": "CSV Report",
            "de": "CSV-Bericht",
            "usage": "report FILE COLUMN",
            "web": false,
            "actions": {
              "report": [
                2
              ]
            }
          },
          "logs": {
            "en": "Log Analyzer",
            "de": "Log-Analyse",
            "usage": "report FILE",
            "web": false,
            "actions": {
              "report": [
                1
              ]
            }
          },
          "subnet": {
            "en": "Subnet Calculator",
            "de": "Subnetzrechner",
            "usage": "inspect CIDR",
            "web": true,
            "actions": {
              "inspect": [
                1
              ]
            }
          },
          "jsonfmt": {
            "en": "JSON Formatter",
            "de": "JSON-Formatierer",
            "usage": "format TEXT",
            "web": true,
            "actions": {
              "format": [
                1
              ]
            }
          },
          "yamlcheck": {
            "en": "YAML Validator",
            "de": "YAML-Validator",
            "usage": "validate TEXT",
            "web": true,
            "actions": {
              "validate": [
                1
              ]
            }
          },
          "base64": {
            "en": "Base64 Codec",
            "de": "Base64-Kodierung",
            "usage": "encode TEXT | decode TEXT",
            "web": true,
            "actions": {
              "encode": [
                1
              ],
              "decode": [
                1
              ]
            }
          },
          "checksum": {
            "en": "SHA-256 Checksum",
            "de": "SHA-256-Prüfsumme",
            "usage": "file PATH",
            "web": false,
            "actions": {
              "file": [
                1
              ]
            }
          },
          "uuid": {
            "en": "UUID Generator",
            "de": "UUID-Generator",
            "usage": "generate COUNT",
            "web": true,
            "actions": {
              "generate": [
                1
              ]
            }
          },
          "textstats": {
            "en": "Text Statistics",
            "de": "Textstatistik",
            "usage": "count TEXT",
            "web": true,
            "actions": {
              "count": [
                1
              ]
            }
          },
          "diff": {
            "en": "Line Diff",
            "de": "Zeilenvergleich",
            "usage": "compare OLD NEW",
            "web": true,
            "actions": {
              "compare": [
                2
              ]
            }
          },
          "urlcodec": {
            "en": "URL Codec",
            "de": "URL-Kodierung",
            "usage": "encode TEXT | decode TEXT",
            "web": true,
            "actions": {
              "encode": [
                1
              ],
              "decode": [
                1
              ]
            }
          },
          "regex": {
            "en": "Regex Tester",
            "de": "Regex-Tester",
            "usage": "match PATTERN TEXT",
            "web": true,
            "actions": {
              "match": [
                2
              ]
            }
          },
          "password": {
            "en": "Password Generator",
            "de": "Passwortgenerator",
            "usage": "generate LENGTH",
            "web": false,
            "actions": {
              "generate": [
                1
              ]
            }
          },
          "diskusage": {
            "en": "Disk Usage",
            "de": "Ordnergrößen",
            "usage": "report DIR",
            "web": false,
            "actions": {
              "report": [
                1
              ]
            }
          },
          "duplicates": {
            "en": "Duplicate Finder",
            "de": "Duplikatsuche",
            "usage": "report DIR",
            "web": false,
            "actions": {
              "report": [
                1
              ]
            }
          },
          "sysinfo": {
            "en": "System Info",
            "de": "Systeminformationen",
            "usage": "report",
            "web": false,
            "actions": {
              "report": [
                0
              ]
            }
          },
          "envcheck": {
            "en": "Environment Check",
            "de": "Umgebungsprüfung",
            "usage": "check NAME",
            "web": false,
            "actions": {
              "check": [
                1
              ]
            }
          },
          "contacts": {
            "en": "Contacts",
            "de": "Kontaktverwaltung",
            "usage": "add NAME EMAIL | list | search QUERY | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "search": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "bookmarks": {
            "en": "Bookmarks",
            "de": "Lesezeichen",
            "usage": "add TITLE URL | list | search QUERY | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "search": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "snippets": {
            "en": "Code Snippets",
            "de": "Code-Sammlung",
            "usage": "add TITLE CODE | list | search QUERY | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "search": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "journal": {
            "en": "Journal",
            "de": "Tagebuch",
            "usage": "add DATE TEXT | list | search QUERY | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "search": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "timetracker": {
            "en": "Time Tracker",
            "de": "Zeiterfassung",
            "usage": "add PROJECT MINUTES | list | summary | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "summary": [
                0
              ],
              "delete": [
                1
              ]
            }
          },
          "reminders": {
            "en": "Reminders",
            "de": "Erinnerungsliste",
            "usage": "add TITLE DATE | list | due DATE | done ID | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "due": [
                1
              ],
              "done": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "pipeline": {
            "en": "Text Pipeline",
            "de": "Text-Automatisierung",
            "usage": "run STEPS TEXT",
            "web": true,
            "actions": {
              "run": [
                2
              ]
            }
          },
          "unitcalc": {
            "en": "Unit Calculator",
            "de": "Einheitenrechner",
            "usage": "convert VALUE FROM TO",
            "web": true,
            "actions": {
              "convert": [
                3
              ]
            }
          },
          "hex": {
            "en": "Hex Codec",
            "de": "Hex-Kodierung",
            "usage": "encode TEXT | decode HEX",
            "web": true,
            "actions": {
              "encode": [
                1
              ],
              "decode": [
                1
              ]
            }
          },
          "slug": {
            "en": "Slug Generator",
            "de": "Slug-Generator",
            "usage": "make TEXT",
            "web": true,
            "actions": {
              "make": [
                1
              ]
            }
          },
          "wordfreq": {
            "en": "Word Frequency",
            "de": "Worthäufigkeit",
            "usage": "count TEXT",
            "web": true,
            "actions": {
              "count": [
                1
              ]
            }
          },
          "linefilter": {
            "en": "Line Filter",
            "de": "Zeilenfilter",
            "usage": "match NEEDLE TEXT",
            "web": true,
            "actions": {
              "match": [
                2
              ]
            }
          },
          "mdtoc": {
            "en": "Markdown Contents",
            "de": "Markdown-Inhaltsverzeichnis",
            "usage": "extract TEXT",
            "web": true,
            "actions": {
              "extract": [
                1
              ]
            }
          },
          "htmlcodec": {
            "en": "HTML Codec",
            "de": "HTML-Kodierung",
            "usage": "escape TEXT | unescape TEXT",
            "web": true,
            "actions": {
              "escape": [
                1
              ],
              "unescape": [
                1
              ]
            }
          },
          "timestamp": {
            "en": "Timestamp Converter",
            "de": "Zeitstempel",
            "usage": "fromunix SECONDS | tounix ISO8601",
            "web": true,
            "actions": {
              "fromunix": [
                1
              ],
              "tounix": [
                1
              ]
            }
          },
          "datecalc": {
            "en": "Date Calculator",
            "de": "Datumsrechner",
            "usage": "days START END | add DATE DAYS",
            "web": true,
            "actions": {
              "days": [
                2
              ],
              "add": [
                2
              ]
            }
          },
          "color": {
            "en": "Color Converter",
            "de": "Farbkonverter",
            "usage": "rgb HEX | hex R G B",
            "web": true,
            "actions": {
              "rgb": [
                1
              ],
              "hex": [
                3
              ]
            }
          },
          "statistics": {
            "en": "Statistics",
            "de": "Statistik",
            "usage": "summary NUMBERS",
            "web": true,
            "actions": {
              "summary": [
                1
              ]
            }
          },
          "semver": {
            "en": "Version Comparator",
            "de": "Versionsvergleich",
            "usage": "compare VERSION_A VERSION_B",
            "web": true,
            "actions": {
              "compare": [
                2
              ]
            }
          },
          "jsonquery": {
            "en": "JSON Pointer",
            "de": "JSON-Pointer",
            "usage": "get JSON POINTER",
            "web": true,
            "actions": {
              "get": [
                2
              ]
            }
          },
          "jsonmerge": {
            "en": "JSON Merge",
            "de": "JSON-Zusammenführung",
            "usage": "merge LEFT RIGHT",
            "web": true,
            "actions": {
              "merge": [
                2
              ]
            }
          },
          "csvtext": {
            "en": "CSV Text Converter",
            "de": "CSV-Textkonverter",
            "usage": "convert TEXT",
            "web": true,
            "actions": {
              "convert": [
                1
              ]
            }
          },
          "projects": {
            "en": "Project Tracker",
            "de": "Projektverwaltung",
            "usage": "add NAME STATUS | list | search QUERY | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "search": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "readinglist": {
            "en": "Reading List",
            "de": "Leseliste",
            "usage": "add TITLE AUTHOR | list | search QUERY | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "search": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "habits": {
            "en": "Habit Tracker",
            "de": "Gewohnheiten",
            "usage": "add NAME DATE | list | search QUERY | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "search": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "tickets": {
            "en": "Ticket Tracker",
            "de": "Ticketverwaltung",
            "usage": "add TITLE PRIORITY | list | search QUERY | delete ID",
            "web": true,
            "actions": {
              "add": [
                2
              ],
              "list": [
                0
              ],
              "search": [
                1
              ],
              "delete": [
                1
              ]
            }
          },
          "workflow": {
            "en": "Automation Studio",
            "de": "Automatisierungsstudio",
            "usage": "save NAME STEPS | list | run ID TEXT | delete ID",
            "web": true,
            "actions": {
              "save": [
                2
              ],
              "list": [
                0
              ],
              "run": [
                2
              ],
              "delete": [
                1
              ]
            }
          },
          "plugin": {
            "en": "Plugin Workbench",
            "de": "Plugin-Werkstatt",
            "usage": "validate MANIFEST | run MANIFEST TEXT",
            "web": true,
            "actions": {
              "validate": [
                1
              ],
              "run": [
                2
              ]
            }
          }
        }
      JSON
      LEGACY = %w[tasks notes inventory budget integrity csv logs subnet].freeze
      def self.valid?(tool, action, count)
        TOOLS.dig(tool, "actions", action)&.include?(count)
      end
      def self.web?(tool)
        TOOLS.dig(tool, "web") == true
      end
    end
  end
end
