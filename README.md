# InstanceTimers for WoW Forever

Keeps track of the five instances per hour. For the WoW Forever client (Interface 16001). Not tested on Blizzard's servers.

## Where it comes from

| | |
|---|---|
| Fork of | https://github.com/MarcelineVQ/InstanceTimers |
| Started from | commit [`5d4e5535c9`](https://github.com/MarcelineVQ/InstanceTimers/commit/5d4e5535c92aeed47e06e7ee143263931401d96c), version not numbered |
| Authors | ehawne |
| Licence | none stated |

This isn't the authors' version but, at least for now, a quick fix of it. If you want to contribute, please consider
the original first: see [CONTRIBUTING.md](CONTRIBUTING.md). Problems with our changes belong here, not with the authors.

## What we changed

- Adapted to the Forever client.
- Running back to your body or reloading inside doesn't add a timer. Battlegrounds don't count.
- A window with a cross to remove a timer, and a minimap button.
- An optional message in chat with how many instances are left.

### Missing compared with the 1.12 version

- The commands `/its rem`, `/its announce` and `/its enabled`. The window has a cross for each timer and a switch for the other two.

More in [CHANGELOG.md](CHANGELOG.md). [Every changed line](https://github.com/daev-code/InstanceTimers/compare/5d4e5535c9...master).

## Install

`git clone https://github.com/daev-code/InstanceTimers.git` in `Interface\AddOns`, or give that link to a tool that installs addons
from git. If you download the zip instead, rename the folder in it to `InstanceTimers`: the game needs that exact name.

It replaces the original version: both use the same folder and settings.

## Tests

Offline, against a simulated game. They need Python with `lupa` and nothing else.

    python -I tests/all.py

`tests/client_names.txt` lists the client's functions and events. Add a name there if a test says it's unknown but the
client has it.

---

The original readme:

Instance Lockout Timers
===

This addon for 1.12 vanilla wow clients tracks your 5 instance lockouts for you.  

Check your current lockouts with either  
```
/instancetimers
/its
```

A limitation of the 1.12 client is that you can't know if your instance entrance is fresh. If you die and have to run back inside a new timer will be formed. In this case you may remove it with the follow commands, which all do the same thing.  
```
/its del
/its delete
/its rem
/its remove
```

* This addon is made by and for `Weird Vibes` of Turtle WoW.
