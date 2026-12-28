/*
 * SSDT-PIT: expose the legacy 8259-compatible PIC and PC-class system timer.
 *
 * QEMU's q35 DSDT does not describe PNP0000 / PNP0100 as ACPI devices.  Windows
 * therefore has no "System timer" device under QEMU, which VMAware 2.8.x
 * reports as CLOCK ("system timers").  Real x86 machines have both devices.
 *
 * Load with:
 *   -acpitable file=/opt/Qemu-kvm/ssdt/ssdt-pit.aml
 */
DefinitionBlock ("", "SSDT", 2, "ALASKA", "A M I   ", 0x20250321)
{
    Scope (\_SB)
    {
        Device (PIT0)
        {
            Name (_HID, "PNP0000")  // 8259-compatible Programmable Interrupt Controller
            Method (_STA, 0, NotSerialized)
            {
                Return (0x0F)
            }
        }

        Device (TIMR)
        {
            Name (_HID, "PNP0100")  // PC-class System Timer
            Method (_STA, 0, NotSerialized)
            {
                Return (0x0F)
            }
        }
    }
}
