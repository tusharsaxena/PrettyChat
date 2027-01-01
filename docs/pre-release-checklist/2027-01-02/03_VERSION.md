# PrettyChat: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in b7f550a5. The owner confirmed it on 2027-01-02.
- Set by:
  - ba052b97adc38202867e8950a94d2c577980b213 RV-PC: re-vendor LibKa0s v1.148.0 and add Tool window scale

The whole proposal is in the ready record: `git show b7f550a5^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added **Tool window scale** to the General page's **Window** tab. It sets the size of the debug console, its copy window and the skin picker, from half to double
- Fixed the Preview, `/pc test` and the skin picker's sample showing names and sums of money in an item link's green. They now take the color your wording sets
- On a first login the skin picker opens a few seconds after you load in, or once the fight is over if you log in during combat
- The **Misc** tab on the Categories page is now called **Discoveries**. Commands still use `Misc`
- `/pc test` says when General visibility is keeping messages from being rewritten, and `/pc diagnostics` shows the text another addon has put over one of PrettyChat's messages
